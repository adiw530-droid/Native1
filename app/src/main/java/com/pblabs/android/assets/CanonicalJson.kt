package com.pblabs.android.assets

import org.json.JSONArray
import org.json.JSONObject

/**
 * Serialisasi JSON kanonik deterministik untuk verifikasi tanda tangan manifest aset:
 * - Seluruh key objek diurutkan leksikografis berdasarkan code unit UTF-16 (`compareTo`).
 * - Tanpa spasi/baris baru di luar nilai string.
 * - Angka bulat dan string di-escape sesuai RFC 8259.
 */
object CanonicalJson {
  fun stringify(value: Any?): String =
    buildString {
      writeValue(value, this)
    }

  private fun writeValue(value: Any?, out: StringBuilder) {
    when (value) {
      null, JSONObject.NULL -> out.append("null")
      is Boolean -> out.append(if (value) "true" else "false")
      is Byte, is Short, is Int, is Long, is java.math.BigInteger -> out.append(value.toString())
      is Number -> {
        val d = value.toDouble()
        require(d.isFinite()) { "Angka non-finite tidak diizinkan pada canonical JSON" }
        if (d == 0.0) {
          out.append("0")
        } else {
          val longVal = value.toLong()
          if (d == longVal.toDouble()) out.append(longVal) else out.append(value.toString())
        }
      }
      is String -> writeEscapedString(value, out)
      is JSONObject -> {
        out.append('{')
        val keys = ArrayList<String>(value.length())
        val iter = value.keys()
        while (iter.hasNext()) keys.add(iter.next())
        keys.sort()
        keys.forEachIndexed { idx, key ->
          if (idx > 0) out.append(',')
          writeEscapedString(key, out)
          out.append(':')
          writeValue(value.opt(key), out)
        }
        out.append('}')
      }
      is JSONArray -> {
        out.append('[')
        for (i in 0 until value.length()) {
          if (i > 0) out.append(',')
          writeValue(value.opt(i), out)
        }
        out.append(']')
      }
      else -> throw IllegalArgumentException("Tipe JSON tidak didukung: ${value::class.java.name}")
    }
  }

  private fun writeEscapedString(s: String, out: StringBuilder) {
    out.append('"')
    for (ch in s) {
      when (ch) {
        '"' -> out.append("\\\"")
        '\\' -> out.append("\\\\")
        '\b' -> out.append("\\b")
        '\u000C' -> out.append("\\f")
        '\n' -> out.append("\\n")
        '\r' -> out.append("\\r")
        '\t' -> out.append("\\t")
        else -> {
          if (ch.code < 0x20) {
            out.append(String.format("\\u%04x", ch.code))
          } else {
            out.append(ch)
          }
        }
      }
    }
    out.append('"')
  }
}
