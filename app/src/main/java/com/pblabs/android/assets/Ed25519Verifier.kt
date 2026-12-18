package com.pblabs.android.assets

import java.math.BigInteger
import java.security.MessageDigest

/**
 * Verifikator tanda tangan Ed25519 murni Kotlin sesuai RFC 8032.
 * Diperlukan agar verifikasi bekerja konsisten mulai Android API 24 (minSdk=24),
 * karena JCA Ed25519 baru tersedia bawaan mulai Android 13 (API 33).
 */
object Ed25519Verifier {
  private val P: BigInteger = BigInteger.ONE.shiftLeft(255).subtract(BigInteger.valueOf(19))
  private val L: BigInteger =
    BigInteger.ONE.shiftLeft(252)
      .add(BigInteger("27742317777372353535851937790883648493"))
  private val D: BigInteger =
    BigInteger.valueOf(-121665)
      .multiply(BigInteger.valueOf(121666).modInverse(P))
      .mod(P)
  private val D2: BigInteger = D.shiftLeft(1).mod(P)
  private val SQRT_M1: BigInteger =
    BigInteger.valueOf(2).modPow(P.subtract(BigInteger.ONE).shiftRight(2), P)
  private val P_MINUS_5_DIV_8: BigInteger = P.subtract(BigInteger.valueOf(5)).shiftRight(3)
  private val BX: BigInteger
  private val BY: BigInteger

  init {
    BY = BigInteger.valueOf(4).multiply(BigInteger.valueOf(5).modInverse(P)).mod(P)
    BX = recoverX(BY, 0) ?: error("Invalid Ed25519 base point")
  }

  private val SPKI_PREFIX =
    byteArrayOf(0x30, 0x2a, 0x30, 0x05, 0x06, 0x03, 0x2b, 0x65, 0x70, 0x03, 0x21, 0x00)

  private data class ExtPoint(
    val x: BigInteger,
    val y: BigInteger,
    val z: BigInteger,
    val t: BigInteger,
  ) {
    companion object {
      val IDENTITY = ExtPoint(BigInteger.ZERO, BigInteger.ONE, BigInteger.ONE, BigInteger.ZERO)

      fun fromAffine(x: BigInteger, y: BigInteger): ExtPoint =
        ExtPoint(x, y, BigInteger.ONE, x.multiply(y).mod(P))
    }
  }

  fun parsePublicKey(rawOrSpki: ByteArray): ByteArray? =
    when {
      rawOrSpki.size == 32 -> rawOrSpki
      rawOrSpki.size == 44 && rawOrSpki.copyOfRange(0, SPKI_PREFIX.size).contentEquals(SPKI_PREFIX) ->
        rawOrSpki.copyOfRange(SPKI_PREFIX.size, 44)
      else -> null
    }

  fun isValidPublicKey(rawOrSpki: ByteArray): Boolean {
    val pk32 = parsePublicKey(rawOrSpki) ?: return false
    val point = decodePoint(pk32) ?: return false
    return !isSmallOrder(point)
  }

  fun decodePublicKeyString(encoded: String): ByteArray? {
    val clean = encoded.trim()
    if (clean.isEmpty()) return null
    val bytes =
      if (clean.matches(Regex("^[0-9a-fA-F]{64}$")) || clean.matches(Regex("^[0-9a-fA-F]{88}$"))) {
        clean.chunked(2).map { it.toInt(16).toByte() }.toByteArray()
      } else {
        decodeBase64Flexible(clean) ?: return null
      }
    val parsed = parsePublicKey(bytes) ?: return null
    return parsed.takeIf { isValidPublicKey(it) }
  }

  fun decodeBase64Flexible(s: String): ByteArray? =
    runCatching {
      val norm = s.trim().replace('-', '+').replace('_', '/')
      if (norm.isEmpty()) return null
      val unpaddedLen = norm.length
      if (unpaddedLen % 4 == 1) return null
      val padded =
        when (unpaddedLen % 4) {
          2 -> if (norm.contains('=')) return null else "$norm=="
          3 -> if (norm.contains('=')) return null else "$norm="
          else -> norm
        }
      val table = IntArray(256) { -1 }
      "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".forEachIndexed { idx, c ->
        table[c.code] = idx
      }
      val out = ArrayList<Byte>((padded.length * 3) / 4)
      var i = 0
      while (i < padded.length) {
        val isLastBlock = (i == padded.length - 4)
        val c0 = table[padded[i].code]
        val c1 = table[padded[i + 1].code]
        if (c0 < 0 || c1 < 0) return null
        val c2Char = padded[i + 2]
        val c3Char = padded[i + 3]
        if (!isLastBlock && (c2Char == '=' || c3Char == '=')) return null
        if (c2Char == '=' && c3Char != '=') return null
        val c2 = if (c2Char == '=') 0 else table[c2Char.code].also { if (it < 0) return null }
        val c3 = if (c3Char == '=') 0 else table[c3Char.code].also { if (it < 0) return null }
        if (c2Char == '=' && (c1 and 0x0F) != 0) return null
        if (c2Char != '=' && c3Char == '=' && (c2 and 0x03) != 0) return null
        val triple = (c0 shl 18) or (c1 shl 12) or (c2 shl 6) or c3
        out.add(((triple ushr 16) and 0xFF).toByte())
        if (c2Char != '=') out.add(((triple ushr 8) and 0xFF).toByte())
        if (c3Char != '=') out.add((triple and 0xFF).toByte())
        i += 4
      }
      out.toByteArray()
    }.getOrNull()

  fun verify(publicKey32: ByteArray, message: ByteArray, signature64: ByteArray): Boolean {
    if (publicKey32.size != 32 || signature64.size != 64) return false
    val pointA = decodePoint(publicKey32) ?: return false
    if (isSmallOrder(pointA)) return false
    val rBytes = signature64.copyOfRange(0, 32)
    val pointR = decodePoint(rBytes) ?: return false
    if (isSmallOrder(pointR)) return false
    val s = leBytesToBigInt(signature64.copyOfRange(32, 64))
    if (s < BigInteger.ZERO || s >= L) return false

    val digest =
      MessageDigest.getInstance("SHA-512").apply {
        update(rBytes)
        update(publicKey32)
        update(message)
      }.digest()
    val k = leBytesToBigInt(digest).mod(L)

    val sb = scalarMul(ExtPoint.fromAffine(BX, BY), s)
    val ka = scalarMul(pointA, k)
    val rhs = add(pointR, ka)
    return pointsEqual(sb, rhs)
  }

  private fun isSmallOrder(point: ExtPoint): Boolean {
    val p2 = doublePoint(point)
    val p4 = doublePoint(p2)
    val p8 = doublePoint(p4)
    return pointsEqual(p8, ExtPoint.IDENTITY)
  }

  private fun decodePoint(enc: ByteArray): ExtPoint? {
    val copy = enc.copyOf()
    val xSign = (copy[31].toInt() ushr 7) and 1
    copy[31] = (copy[31].toInt() and 0x7F).toByte()
    val y = leBytesToBigInt(copy)
    if (y >= P) return null
    val x = recoverX(y, xSign) ?: return null
    return ExtPoint.fromAffine(x, y)
  }

  private fun recoverX(y: BigInteger, xSign: Int): BigInteger? {
    val y2 = y.multiply(y).mod(P)
    val u = y2.subtract(BigInteger.ONE).mod(P)
    val v = D.multiply(y2).add(BigInteger.ONE).mod(P)
    if (v == BigInteger.ZERO) return null
    val uv3 = u.multiply(v.pow(3)).mod(P)
    val uv7 = u.multiply(v.pow(7)).mod(P)
    var x = uv3.multiply(uv7.modPow(P_MINUS_5_DIV_8, P)).mod(P)
    val check = v.multiply(x).multiply(x).mod(P)
    if (check != u) {
      if (check == u.negate().mod(P)) {
        x = x.multiply(SQRT_M1).mod(P)
      } else {
        return null
      }
    }
    if (x == BigInteger.ZERO && xSign == 1) return null
    if (x.testBit(0) != (xSign == 1)) {
      x = P.subtract(x)
    }
    return x
  }

  private fun add(a: ExtPoint, b: ExtPoint): ExtPoint {
    val yMinusX1 = a.y.subtract(a.x).mod(P)
    val yMinusX2 = b.y.subtract(b.x).mod(P)
    val aVal = yMinusX1.multiply(yMinusX2).mod(P)
    val yPlusX1 = a.y.add(a.x).mod(P)
    val yPlusX2 = b.y.add(b.x).mod(P)
    val bVal = yPlusX1.multiply(yPlusX2).mod(P)
    val cVal = a.t.multiply(D2).multiply(b.t).mod(P)
    val dVal = a.z.multiply(BigInteger.valueOf(2)).multiply(b.z).mod(P)
    val eVal = bVal.subtract(aVal).mod(P)
    val fVal = dVal.subtract(cVal).mod(P)
    val gVal = dVal.add(cVal).mod(P)
    val hVal = bVal.add(aVal).mod(P)
    return ExtPoint(
      x = eVal.multiply(fVal).mod(P),
      y = gVal.multiply(hVal).mod(P),
      z = fVal.multiply(gVal).mod(P),
      t = eVal.multiply(hVal).mod(P),
    )
  }

  private fun doublePoint(p: ExtPoint): ExtPoint {
    val aVal = p.x.multiply(p.x).mod(P)
    val bVal = p.y.multiply(p.y).mod(P)
    val cVal = p.z.multiply(p.z).shiftLeft(1).mod(P)
    val hVal = aVal.add(bVal).mod(P)
    val xPlusY = p.x.add(p.y).mod(P)
    val eVal = hVal.subtract(xPlusY.multiply(xPlusY)).mod(P)
    val gVal = aVal.subtract(bVal).mod(P)
    val fVal = cVal.add(gVal).mod(P)
    return ExtPoint(
      x = eVal.multiply(fVal).mod(P),
      y = gVal.multiply(hVal).mod(P),
      z = fVal.multiply(gVal).mod(P),
      t = eVal.multiply(hVal).mod(P),
    )
  }

  private fun scalarMul(point: ExtPoint, scalar: BigInteger): ExtPoint {
    var acc = ExtPoint.IDENTITY
    var cur = point
    val bitLen = scalar.bitLength()
    for (i in 0 until bitLen) {
      if (scalar.testBit(i)) acc = add(acc, cur)
      cur = doublePoint(cur)
    }
    return acc
  }

  private fun pointsEqual(a: ExtPoint, b: ExtPoint): Boolean {
    val xEq = a.x.multiply(b.z).subtract(b.x.multiply(a.z)).mod(P) == BigInteger.ZERO
    val yEq = a.y.multiply(b.z).subtract(b.y.multiply(a.z)).mod(P) == BigInteger.ZERO
    return xEq && yEq
  }

  private fun leBytesToBigInt(bytes: ByteArray): BigInteger {
    val be = ByteArray(bytes.size)
    for (i in bytes.indices) be[i] = bytes[bytes.size - 1 - i]
    return BigInteger(1, be)
  }
}
