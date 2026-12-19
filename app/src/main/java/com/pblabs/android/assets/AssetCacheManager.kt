package com.pblabs.android.assets

import android.content.Context
import com.pblabs.android.config.PblabsConfig
import com.pblabs.android.security.CryptoTokenStore
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import okhttp3.Call
import okhttp3.OkHttpClient
import okhttp3.Request
import java.io.File
import java.io.FileInputStream
import java.io.RandomAccessFile
import java.security.MessageDigest
import java.util.concurrent.TimeUnit

enum class AssetSyncStage {
  IDLE,
  VERIFYING_MANIFEST,
  DOWNLOADING,
  VERIFYING_FILES,
  SWAPPING,
  READY,
  FAILED,
}

data class AssetSyncProgress(
  val stage: AssetSyncStage,
  val percent: Int,
  val bytesDownloaded: Long,
  val totalBytes: Long,
  val currentFile: String = "",
  val errorMessage: String? = null,
)

data class ContentRangeSpec(
  val start: Long,
  val end: Long,
  val total: Long,
)

sealed class AssetSyncResult {
  data class Ready(
    val manifestVersion: Long,
    val activeDir: File,
    val verifiedManifest: VerifiedAssetManifest? = null,
  ) : AssetSyncResult()
  data class Failed(val reason: String) : AssetSyncResult()
}

fun interface DirectorySwapper {
  fun move(source: File, target: File): Boolean
}

/**
 * Pengelola cache aset lokal terverifikasi (disimpan di noBackupFilesDir/pblabs_assets, bukan di dalam APK).
 * Mendukung HTTP Range + validasi Content-Range, pra-cek kapasitas penyimpanan, verifikasi ukuran & SHA-256 per file, serta atomic swap dengan rollback.
 */
class AssetCacheManager(
  private val rootDir: File,
  private val callFactory: Call.Factory = defaultClient(),
  private val allowLoopbackHttpForTest: Boolean = false,
  private val usableSpaceProvider: (File) -> Long = { dir -> dir.usableSpace },
  private val storageMarginBytes: Long = DEFAULT_STORAGE_MARGIN_BYTES,
  private val directorySwapper: DirectorySwapper = DirectorySwapper { src, dst -> src.renameTo(dst) },
) {
  constructor(
    context: Context,
    callFactory: Call.Factory = defaultClient(),
    allowLoopbackHttpForTest: Boolean = false,
  ) : this(
    rootDir = File(context.noBackupFilesDir, "pblabs_assets"),
    callFactory = callFactory,
    allowLoopbackHttpForTest = allowLoopbackHttpForTest,
  )

  private val activeDir = File(rootDir, "active")
  private val stagingBaseDir = File(rootDir, "staging")
  private val metaDir = File(rootDir, "meta")
  private val activeVersionFile = File(metaDir, "active_version.txt")
  private val syncMutex = Mutex()

  fun activeDirectory(): File = activeDir

  fun openVerifiedAsset(relativePath: String): File? {
    if (!AssetManifestVerifier.isSafeRelativePath(relativePath)) return null
    val candidate = File(activeDir, relativePath)
    val canonicalRoot = activeDir.canonicalPath
    val canonicalCandidate = candidate.canonicalPath
    if (!canonicalCandidate.startsWith("$canonicalRoot${File.separator}")) return null
    return candidate.takeIf { it.isFile }
  }

  fun currentActiveVersion(): Long =
    runCatching {
      if (activeVersionFile.isFile) activeVersionFile.readText().trim().toLong() else 0L
    }.getOrDefault(0L)

  suspend fun syncAssets(
    config: PblabsConfig,
    tokenStore: CryptoTokenStore,
    onProgress: (AssetSyncProgress) -> Unit,
  ): AssetSyncResult =
    syncMutex.withLock {
      withContext(Dispatchers.IO) {
        coroutineContext.ensureActive()
        rootDir.mkdirs()
        metaDir.mkdirs()
        onProgress(AssetSyncProgress(AssetSyncStage.VERIFYING_MANIFEST, 0, 0L, 0L))

      if (!PblabsConfig.isValidBackendUrl(config.assetManifestUrl, allowLoopbackHttpForTest)) {
        val msg = "URL manifest aset tidak valid."
        onProgress(AssetSyncProgress(AssetSyncStage.FAILED, 0, 0L, 0L, errorMessage = msg))
        return@withContext AssetSyncResult.Failed(msg)
      }

      val manifestRaw =
        try {
          fetchString(config.assetManifestUrl)
        } catch (e: Exception) {
          val msg = "Gagal mengunduh manifest aset: ${e.message ?: "kesalahan jaringan"}"
          onProgress(AssetSyncProgress(AssetSyncStage.FAILED, 0, 0L, 0L, errorMessage = msg))
          return@withContext AssetSyncResult.Failed(msg)
        }

      val lastVerified = maxOf(currentActiveVersion(), tokenStore.getLastVerifiedManifestVersion())
      val verified =
        when (
          val res =
            AssetManifestVerifier.verifyAndParse(
              rawJson = manifestRaw,
              publicKeyEncoded = config.manifestPublicKeyEd25519,
              lastVerifiedVersion = lastVerified,
              currentAppVersionCode = config.appVersionCode,
              allowLoopbackHttpForTest = allowLoopbackHttpForTest,
            )
        ) {
          is ManifestVerificationResult.Invalid -> {
            onProgress(AssetSyncProgress(AssetSyncStage.FAILED, 0, 0L, 0L, errorMessage = res.reason))
            return@withContext AssetSyncResult.Failed(res.reason)
          }
          is ManifestVerificationResult.Valid -> res.manifest
        }

      val totalBytes = verified.files.sumOf { it.size }.coerceAtLeast(1L)
      if (currentActiveVersion() == verified.manifestVersion && verifyAllFilesInDir(activeDir, verified.files)) {
        tokenStore.setLastVerifiedManifestVersion(verified.manifestVersion)
        onProgress(AssetSyncProgress(AssetSyncStage.READY, 100, totalBytes, totalBytes))
        return@withContext AssetSyncResult.Ready(verified.manifestVersion, activeDir, verified)
      }

      val stageDir = File(stagingBaseDir, "v${verified.manifestVersion}")
      stageDir.mkdirs()

      // Pra-cek kapasitas penyimpanan sebelum mengunduh agar tidak gagal mendadak di tengah staging.
      var remainingBytesNeeded = 0L
      for (entry in verified.files) {
        val target = resolveSafeChild(stageDir, entry.path)
          ?: return@withContext fail(onProgress, "Path aset tidak aman: ${entry.path}")
        val alreadyStaged = target.isFile && target.length() == entry.size && sha256File(target) == entry.sha256
        if (!alreadyStaged) {
          val partFile = File(target.parentFile, "${target.name}.part")
          val partialLen = if (partFile.isFile && partFile.length() <= entry.size) partFile.length() else 0L
          remainingBytesNeeded += (entry.size - partialLen).coerceAtLeast(0L)
        }
      }
      val requiredBytes = remainingBytesNeeded + storageMarginBytes
      val availableBytes = usableSpaceProvider(rootDir)
      if (availableBytes < requiredBytes) {
        return@withContext fail(
          onProgress,
          "Penyimpanan perangkat tidak mencukupi (tersedia $availableBytes byte, dibutuhkan minimal $requiredBytes byte).",
        )
      }

      var completedBytes = 0L
      for (entry in verified.files) {
        val target = resolveSafeChild(stageDir, entry.path)
          ?: return@withContext fail(onProgress, "Path aset tidak aman: ${entry.path}")
        target.parentFile?.mkdirs()

        if (target.isFile && target.length() == entry.size && sha256File(target) == entry.sha256) {
          completedBytes += entry.size
          onProgress(progress(AssetSyncStage.DOWNLOADING, completedBytes, totalBytes, entry.path))
          continue
        }

        // Reuse identical file already in activeDir to save bandwidth during incremental updates.
        val existingActive = resolveSafeChild(activeDir, entry.path)
        if (existingActive != null && existingActive.isFile && existingActive.length() == entry.size && sha256File(existingActive) == entry.sha256) {
          existingActive.copyTo(target, overwrite = true)
          completedBytes += entry.size
          onProgress(progress(AssetSyncStage.DOWNLOADING, completedBytes, totalBytes, entry.path))
          continue
        }

        val partFile = File(target.parentFile, "${target.name}.part")
        try {
          downloadWithRangeResume(
            url = "${verified.baseUrl}/${entry.path}",
            partFile = partFile,
            expectedSize = entry.size,
            onCheckActive = { coroutineContext.ensureActive() },
            onBytesAdvanced = { fileBytes ->
              val currentTotal = (completedBytes + fileBytes).coerceAtMost(totalBytes)
              onProgress(progress(AssetSyncStage.DOWNLOADING, currentTotal, totalBytes, entry.path))
            },
          )
        } catch (e: kotlinx.coroutines.CancellationException) {
          throw e
        } catch (e: Exception) {
          return@withContext fail(onProgress, "Unduhan ${entry.path} gagal: ${e.message}")
        }

        val actualLen = partFile.length()
        if (actualLen < entry.size) {
          // Pertahankan .part parsial agar percobaan berikutnya dapat melanjutkan via HTTP Range.
          return@withContext fail(
            onProgress,
            "Respons server untuk ${entry.path} terputus/tidak lengkap ($actualLen dari ${entry.size} byte).",
          )
        }
        if (actualLen > entry.size) {
          partFile.delete()
          return@withContext fail(onProgress, "Ukuran file ${entry.path} melebihi manifest ($actualLen > ${entry.size}).")
        }

        onProgress(progress(AssetSyncStage.VERIFYING_FILES, (completedBytes + entry.size).coerceAtMost(totalBytes), totalBytes, entry.path))
        val actualHash = sha256File(partFile)
        if (actualHash != entry.sha256) {
          partFile.delete()
          return@withContext fail(onProgress, "Checksum SHA-256 ${entry.path} tidak cocok.")
        }
        if (target.exists()) target.delete()
        if (!partFile.renameTo(target)) {
          return@withContext fail(onProgress, "Gagal memindahkan file terverifikasi ${entry.path}.")
        }
        completedBytes += entry.size
      }

      coroutineContext.ensureActive()
      onProgress(progress(AssetSyncStage.SWAPPING, totalBytes, totalBytes, ""))
      if (!atomicSwapStagingToActive(stageDir, verified.manifestVersion)) {
        return@withContext fail(onProgress, "Gagal melakukan atomic swap direktori aset; versi aktif sebelumnya dipertahankan.")
      }
      tokenStore.setLastVerifiedManifestVersion(verified.manifestVersion)
      onProgress(AssetSyncProgress(AssetSyncStage.READY, 100, totalBytes, totalBytes))
      AssetSyncResult.Ready(verified.manifestVersion, activeDir, verified)
      }
    }

  private fun downloadWithRangeResume(
    url: String,
    partFile: File,
    expectedSize: Long,
    onCheckActive: () -> Unit = {},
    onBytesAdvanced: (Long) -> Unit,
  ) {
    onCheckActive()
    if (expectedSize == 0L) {
      partFile.writeBytes(ByteArray(0))
      onBytesAdvanced(0L)
      return
    }
    var resumeOffset = if (partFile.isFile) partFile.length() else 0L
    if (resumeOffset > expectedSize) {
      partFile.delete()
      resumeOffset = 0L
    }
    if (resumeOffset == expectedSize) {
      onBytesAdvanced(expectedSize)
      return
    }

    val reqBuilder = Request.Builder().url(url).get()
    if (resumeOffset > 0L) {
      reqBuilder.header("Range", "bytes=$resumeOffset-")
    }
    callFactory.newCall(reqBuilder.build()).execute().use { res ->
      when (res.code) {
        206 -> {
          val crHeader = res.header("Content-Range")
            ?: throw IllegalStateException("Server 206 tanpa header Content-Range")
          val cr = parseContentRange(crHeader)
            ?: throw IllegalStateException("Format Content-Range tidak valid: $crHeader")
          if (cr.start != resumeOffset || cr.total != expectedSize || cr.end >= expectedSize) {
            throw IllegalStateException("Rentang Content-Range tidak cocok: $crHeader")
          }
          appendStream(res.body?.byteStream() ?: throw IllegalStateException("Body 206 kosong"), partFile, resumeOffset, onCheckActive, onBytesAdvanced)
        }
        200 -> {
          if (partFile.exists()) partFile.delete()
          appendStream(res.body?.byteStream() ?: throw IllegalStateException("Body 200 kosong"), partFile, 0L, onCheckActive, onBytesAdvanced)
        }
        else -> throw IllegalStateException("HTTP ${res.code} saat mengunduh aset")
      }
    }
  }

  private fun appendStream(
    input: java.io.InputStream,
    partFile: File,
    startOffset: Long,
    onCheckActive: () -> Unit,
    onBytesAdvanced: (Long) -> Unit,
  ) {
    var written = startOffset
    RandomAccessFile(partFile, "rw").use { raf ->
      raf.seek(startOffset)
      val buf = ByteArray(16 * 1024)
      input.use { stream ->
        while (true) {
          onCheckActive()
          val read = stream.read(buf)
          if (read <= 0) break
          raf.write(buf, 0, read)
          written += read
          onBytesAdvanced(written)
        }
      }
    }
  }

  private fun atomicSwapStagingToActive(stageDir: File, version: Long): Boolean {
    val backupOld = File(rootDir, "active_old_${System.currentTimeMillis()}")
    if (activeDir.exists()) {
      if (!directorySwapper.move(activeDir, backupOld)) return false
    }
    if (!directorySwapper.move(stageDir, activeDir)) {
      if (backupOld.exists()) directorySwapper.move(backupOld, activeDir)
      return false
    }
    return try {
      activeVersionFile.writeText(version.toString())
      if (backupOld.exists()) backupOld.deleteRecursively()
      stagingBaseDir.listFiles()?.forEach { it.deleteRecursively() }
      true
    } catch (_: Exception) {
      val failedNew = File(rootDir, "active_failed_${System.currentTimeMillis()}")
      if (activeDir.exists()) directorySwapper.move(activeDir, failedNew)
      if (backupOld.exists()) directorySwapper.move(backupOld, activeDir)
      failedNew.deleteRecursively()
      false
    }
  }

  private fun verifyAllFilesInDir(dir: File, entries: List<AssetFileEntry>): Boolean {
    if (!dir.isDirectory) return false
    return entries.all { e ->
      val f = resolveSafeChild(dir, e.path) ?: return@all false
      f.isFile && f.length() == e.size && sha256File(f) == e.sha256
    }
  }

  private fun resolveSafeChild(base: File, relativePath: String): File? {
    if (!AssetManifestVerifier.isSafeRelativePath(relativePath)) return null
    val child = File(base, relativePath)
    val baseCanonical = base.canonicalPath
    val childCanonical = child.canonicalPath
    return if (childCanonical.startsWith("$baseCanonical${File.separator}")) child else null
  }

  private fun fetchString(url: String): String {
    val req = Request.Builder().url(url).get().build()
    callFactory.newCall(req).execute().use { res ->
      if (!res.isSuccessful) throw IllegalStateException("HTTP ${res.code}")
      return res.body?.string() ?: throw IllegalStateException("Body manifest kosong")
    }
  }

  private fun progress(
    stage: AssetSyncStage,
    done: Long,
    total: Long,
    file: String,
  ): AssetSyncProgress {
    val pct = ((done.toDouble() / total.toDouble()) * 100.0).toInt().coerceIn(0, 100)
    return AssetSyncProgress(stage, pct, done, total, file)
  }

  private fun fail(onProgress: (AssetSyncProgress) -> Unit, reason: String): AssetSyncResult.Failed {
    onProgress(AssetSyncProgress(AssetSyncStage.FAILED, 0, 0L, 0L, errorMessage = reason))
    return AssetSyncResult.Failed(reason)
  }

  companion object {
    private const val DEFAULT_STORAGE_MARGIN_BYTES = 1024L * 1024L
    private val CONTENT_RANGE_REGEX = Regex("^bytes\\s+(\\d+)-(\\d+)/(\\d+)$")

    fun parseContentRange(header: String): ContentRangeSpec? {
      val m = CONTENT_RANGE_REGEX.matchEntire(header.trim()) ?: return null
      val start = m.groupValues[1].toLongOrNull() ?: return null
      val end = m.groupValues[2].toLongOrNull() ?: return null
      val total = m.groupValues[3].toLongOrNull() ?: return null
      if (start < 0L || end < start || total <= end) return null
      return ContentRangeSpec(start, end, total)
    }

    fun sha256File(file: File): String {
      val md = MessageDigest.getInstance("SHA-256")
      val buf = ByteArray(16 * 1024)
      FileInputStream(file).use { fis ->
        while (true) {
          val read = fis.read(buf)
          if (read <= 0) break
          md.update(buf, 0, read)
        }
      }
      return md.digest().joinToString("") { "%02x".format(it) }
    }

    fun defaultClient(): OkHttpClient =
      OkHttpClient.Builder()
        .connectTimeout(15, TimeUnit.SECONDS)
        .readTimeout(30, TimeUnit.SECONDS)
        .build()
  }
}
