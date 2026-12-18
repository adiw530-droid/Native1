package com.pblabs.android.runtime

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager

/**
 * Pemetaan resmi PowerManager.THERMAL_STATUS_* (Android API 29+):
 * NONE = 0, LIGHT = 1, MODERATE = 2, SEVERE = 3, CRITICAL = 4, EMERGENCY = 5, SHUTDOWN = 6.
 */
enum class AndroidThermalStatus(val code: Int, val label: String) {
  NONE(0, "NONE"),
  LIGHT(1, "LIGHT"),
  MODERATE(2, "MODERATE"),
  SEVERE(3, "SEVERE"),
  CRITICAL(4, "CRITICAL"),
  EMERGENCY(5, "EMERGENCY"),
  SHUTDOWN(6, "SHUTDOWN"),
  ;

  companion object {
    fun fromPowerManagerCode(code: Int): AndroidThermalStatus? =
      entries.firstOrNull { it.code == code }
  }
}

enum class BatteryTemperatureAdvisory {
  NORMAL,
  WARM,
  HOT,
  UNKNOWN,
}

sealed class ThermalReading {
  abstract fun summaryLabel(): String

  /** API >= 29: status resmi PowerManager.getCurrentThermalStatus(). */
  data class PlatformThermalStatus(
    val status: AndroidThermalStatus,
    val batteryTempCelsius: Float?,
  ) : ThermalReading() {
    override fun summaryLabel(): String =
      if (batteryTempCelsius != null) {
        "${status.label} (${status.code}) • Baterai ${"%.1f".format(batteryTempCelsius)}°C"
      } else {
        "${status.label} (${status.code})"
      }
  }

  /**
   * API < 29 (Android 7.0–9 / API 24–28): PowerManager thermal status belum tersedia.
   * Temperatur baterai HANYA dipakai sebagai indikator tambahan, tidak pernah disamakan
   * dengan status ThermalManager.
   */
  data class LegacyBatteryAdvisory(
    val batteryTempCelsius: Float?,
    val advisory: BatteryTemperatureAdvisory,
  ) : ThermalReading() {
    override fun summaryLabel(): String =
      if (batteryTempCelsius != null) {
        "Indikator Baterai API<29: ${"%.1f".format(batteryTempCelsius)}°C (${advisory.name})"
      } else {
        "Indikator Baterai API<29: Tidak tersedia"
      }
  }
}

/**
 * Pemantau termal Android dengan pemisahan tegas antara API >= 29 (Thermal Status API resmi)
 * dan API < 29 (indikator tambahan temperatur baterai semata).
 */
class ThermalMonitor(
  private val sdkIntProvider: () -> Int = { Build.VERSION.SDK_INT },
  private val platformThermalStatusCodeProvider: () -> Int?,
  private val batteryTempTenthsCProvider: () -> Int?,
) {
  constructor(context: Context) : this(
    sdkIntProvider = { Build.VERSION.SDK_INT },
    platformThermalStatusCodeProvider = {
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        val pm = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
        pm?.currentThermalStatus
      } else {
        null
      }
    },
    batteryTempTenthsCProvider = {
      val intent = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
      val raw = intent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE) ?: Int.MIN_VALUE
      if (raw == Int.MIN_VALUE) null else raw
    },
  )

  fun read(): ThermalReading {
    val tempC = batteryTempTenthsCProvider()?.let { it / 10f }
    if (sdkIntProvider() >= Build.VERSION_CODES.Q) {
      val code = platformThermalStatusCodeProvider()
      val mapped = code?.let { AndroidThermalStatus.fromPowerManagerCode(it) }
      if (mapped != null) {
        return ThermalReading.PlatformThermalStatus(
          status = mapped,
          batteryTempCelsius = tempC,
        )
      }
    }
    return ThermalReading.LegacyBatteryAdvisory(
      batteryTempCelsius = tempC,
      advisory = classifyBatteryAdvisory(tempC),
    )
  }

  companion object {
    fun classifyBatteryAdvisory(tempC: Float?): BatteryTemperatureAdvisory =
      when {
        tempC == null -> BatteryTemperatureAdvisory.UNKNOWN
        tempC >= 43.0f -> BatteryTemperatureAdvisory.HOT
        tempC >= 38.0f -> BatteryTemperatureAdvisory.WARM
        else -> BatteryTemperatureAdvisory.NORMAL
      }
  }
}
