package com.rs6apps.TransitICScanner

import android.nfc.tech.NfcF
import androidx.annotation.StringRes
import java.io.ByteArrayOutputStream
import android.util.Log
import java.io.IOException

// iOS の Scan/FeliCa/FeliCaTagReading.swift に対応する。
// 各カードの読取処理はこの interface だけに依存させる。

/// 読取の失敗。messageRes は読取画面に表示する文言（iOS の localizedDescription 相当）。
class ScanReadException(@StringRes val messageRes: Int, vararg val formatArgs: Any) : Exception()

/// CoreNFC の completionHandler(status1, status2, blockData, error) に対応する応答。
data class FeliCaReadResponse(val status1: Int, val status2: Int, val blocks: List<ByteArray>)

interface FeliCaTagReading {
    /// カードの IDm（8 byte）
    val currentIDm: ByteArray

    /// `NFCFeliCaTag.readWithoutEncryption` と同じ契約で、指定ブロックを読み取る。
    /// - serviceCodeList: サービスコード（リトルエンディアン 2 byte）の配列
    /// - blockList: ブロックリストエレメント（2 byte: 0x80 | サービス番号, ブロック番号）
    fun readWithoutEncryption(serviceCodeList: List<ByteArray>, blockList: List<ByteArray>): FeliCaReadResponse
}

/// Android の NfcF で FeliCa のコマンドを送る実装（CoreNFC の NFCFeliCaTag に対応）。
/// 送信は長さバイト付きのフレームで行う（[transceiveFeliCaFrame]）。応答は長さバイトの有無の両方を受け付ける。
class NfcFFeliCaTag(private val nfcF: NfcF, override val currentIDm: ByteArray) : FeliCaTagReading {
    override fun readWithoutEncryption(
        serviceCodeList: List<ByteArray>,
        blockList: List<ByteArray>
    ): FeliCaReadResponse {
        val command = buildReadWithoutEncryptionCommand(currentIDm, serviceCodeList, blockList)
        val response = try {
            transceiveFeliCaFrame(nfcF, command)
        } catch (e: IOException) {
            Log.w(TAG, "read transceive failed: ${e.message}")
            throw ScanReadException(R.string.scan_error_read)
        }
        return parseReadWithoutEncryptionResponse(response)
    }
}

/// Read Without Encryption のコマンド本体（長さバイトなし）を組み立てる。
/// [0x06][IDm 8][サービス数][サービスコード…][ブロック数][ブロックエレメント…]
internal fun buildReadWithoutEncryptionCommand(
    idm: ByteArray,
    serviceCodeList: List<ByteArray>,
    blockList: List<ByteArray>
): ByteArray {
    val command = ByteArrayOutputStream()
    command.write(0x06)
    command.write(idm)
    command.write(serviceCodeList.size)
    serviceCodeList.forEach { command.write(it) }
    command.write(blockList.size)
    blockList.forEach { command.write(it) }
    return command.toByteArray()
}

/// 応答を解析する。構成は [応答コード 0x07][IDm 8][SF1][SF2][ブロック数][ブロック 16 byte × 数]。
/// 先頭が応答全体の長さに等しい場合は長さバイトとして取り除く。
internal fun parseReadWithoutEncryptionResponse(raw: ByteArray): FeliCaReadResponse {
    val body = stripLengthByte(raw)
    if (body.size < 12 || body[0] != 0x07.toByte()) {
        throw ScanReadException(R.string.scan_error_read)
    }
    val status1 = body[9].unsigned()
    val status2 = body[10].unsigned()
    if (status1 != 0 || status2 != 0) {
        return FeliCaReadResponse(status1, status2, emptyList())
    }
    val count = body[11].unsigned()
    if (body.size < 12 + count * 16) {
        throw ScanReadException(R.string.scan_error_read)
    }
    val blocks = (0 until count).map { body.copyOfRange(12 + it * 16, 12 + (it + 1) * 16) }
    return FeliCaReadResponse(0, 0, blocks)
}

/// システムコードを指定してポーリングし、応答があれば true を返す（CoreNFC の feliCaSystemCodes に相当）。
internal fun pollFeliCaSystem(nfcF: NfcF, systemCode: ByteArray): Boolean {
    // Polling: コマンド 0x00, システムコード 2 byte（上位→下位）, 要求コード 0x01, タイムスロット 0x00
    val command = byteArrayOf(0x00, systemCode[0], systemCode[1], 0x01, 0x00)
    val response = try {
        transceiveFeliCaFrame(nfcF, command)
    } catch (e: IOException) {
        Log.w(TAG, "poll transceive failed: ${e.message}")
        return false
    }
    val body = stripLengthByte(response)
    return body.isNotEmpty() && body[0] == 0x01.toByte()
}

/// 実機（Android 17）での確認: 長さバイトなしのフレームは「Tag was lost」（応答タイムアウト）になり、
/// 長さバイト付き（長さ = 本体の長さ + 1）のフレームでは応答が返った。
/// そのため NfcF.transceive へは長さバイトを付けて渡す。
internal fun transceiveFeliCaFrame(nfcF: NfcF, body: ByteArray): ByteArray =
    nfcF.transceive(byteArrayOf((body.size + 1).toByte()) + body)

internal fun stripLengthByte(raw: ByteArray): ByteArray =
    if (raw.isNotEmpty() && raw[0].unsigned() == raw.size) raw.copyOfRange(1, raw.size) else raw

internal fun Byte.unsigned(): Int = toInt() and 0xFF

internal fun hexToBytes(hex: String): ByteArray =
    hex.chunked(2).map { it.toInt(16).toByte() }.toByteArray()

internal fun ByteArray.toHexString(): String = joinToString("") { it.unsigned().toString(16).uppercase().padStart(2, '0') }

private const val TAG = "FeliCa"
