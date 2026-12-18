package com.pblabs.android.runtime

import android.os.SystemClock

/**
 * Manajemen deadline handoff berbasis waktu monotonic lokal + hostEpoch.
 * Tidak pernah membandingkan langsung wall-clock server dengan SystemClock.elapsedRealtime():
 * selisih TTL dihitung di domain waktu server, lalu dijangkarkan ke jam monotonic perangkat.
 */
class MonotonicDeadlineClock(
  private val monotonicClockMs: () -> Long = { SystemClock.elapsedRealtime() },
) {
  data class AnchoredDeadline(
    val hostEpoch: Long,
    val remainingMsAtAnchor: Long,
    val localMonotonicDeadlineMs: Long,
  ) {
    fun isExpired(nowMonotonicMs: Long): Boolean = nowMonotonicMs >= localMonotonicDeadlineMs

    fun remainingMs(nowMonotonicMs: Long): Long =
      (localMonotonicDeadlineMs - nowMonotonicMs).coerceAtLeast(0L)
  }

  private var currentEpoch: Long = 0L

  fun activeEpoch(): Long = currentEpoch

  fun advanceEpoch(nextEpoch: Long): Boolean {
    if (nextEpoch <= currentEpoch) return false
    currentEpoch = nextEpoch
    return true
  }

  fun isCommandEpochValid(commandEpoch: Long): Boolean =
    commandEpoch > 0L && commandEpoch == currentEpoch

  fun anchorServerDeadline(
    hostEpoch: Long,
    serverNowEpochMs: Long,
    serverDeadlineEpochMs: Long,
  ): AnchoredDeadline {
    require(hostEpoch >= currentEpoch) { "Epoch host usang ($hostEpoch < $currentEpoch)" }
    val remainingMs = (serverDeadlineEpochMs - serverNowEpochMs).coerceAtLeast(0L)
    val anchorNow = monotonicClockMs()
    return AnchoredDeadline(
      hostEpoch = hostEpoch,
      remainingMsAtAnchor = remainingMs,
      localMonotonicDeadlineMs = anchorNow + remainingMs,
    )
  }

  fun isExpired(deadline: AnchoredDeadline): Boolean =
    deadline.isExpired(monotonicClockMs())
}
