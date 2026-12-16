package com.rs6apps.TransitICScanner

import java.time.LocalDate

// 交通系IC（Suica）の読取。iOS の CardDefine/jpIC/jpIC.swift の読取処理（jpICRead 系）と同じ手順。
// 参考: http://jennychan.web.fc2.com/format/suica.html
//
// テスト用に Suica のみ移植している。SAPICA / IruCa / icsca など他の交通系ICは未移植。

/// 残高のサービスコード 0x008B（リトルエンディアンで送る）
private val jpICServiceBalance = byteArrayOf(0x8B.toByte(), 0x00)

/// 履歴のサービスコード 0x090F（リトルエンディアンで送る）
private val jpICServiceHistory = byteArrayOf(0x0F, 0x09)

/// 履歴の最大件数（iOS と同じく 20 件まで）
private const val jpICMaxHistoryBlocks = 20

/// 1 回の読み取りで取得するブロック数（iOS と同じ）
private const val jpICBlocksPerRead = 10

/// IDm から種別を判定する表。文字 '.' は任意の 1 文字に一致する（iOS の JPICCheckID と同じ）。
internal data class JPICCheckID(val name: String, val maker: String, val card: String?, val mobile: String?)

internal val jpICCheckIDs = listOf(
    JPICCheckID(name = "card.suica", maker = ".112", card = "0312", mobile = null),
    JPICCheckID(name = "card.suica", maker = ".114", card = "0114", mobile = null),
    JPICCheckID(name = "card.apple", maker = ".139", card = null, mobile = "E6F5"),
    JPICCheckID(name = "card.phone", maker = ".140", card = null, mobile = "B660"),
)

/// 交通系ICを読み取る。残高が読めなければ null（失敗扱い）。履歴の失敗は空リストとして続行する。
internal fun jpICRead(tag: FeliCaTagReading, historyCount: Int): ScanResult? {
    val balance = jpICBalance(tag) ?: return null
    // 履歴の失敗は読取全体を失敗にせず空の履歴として扱う（iOS は nil を返すが、表示は空と同じ）
    val history = jpICHistory(tag, historyCount).orEmpty()
    val idm = tag.currentIDm.toHexString()
    // 種別が判定できない場合は空文字（iOS と同じ）
    val cardType = jpICCheckCardType(idm, jpICCheckIDs)

    return ScanResult(
        balance = balance.toDouble(),
        idm = idm,
        cardType = cardType,
        history = history,
        converter = ConverterType.jpIC
    )
}

/// 残高を取得する。ブロックが空なら null。
internal fun jpICBalance(tag: FeliCaTagReading): Int? {
    val response = tag.readWithoutEncryption(
        serviceCodeList = listOf(jpICServiceBalance),
        blockList = listOf(byteArrayOf(0x80.toByte(), 0x00))
    )
    if (response.status1 != 0 || response.status2 != 0) {
        throw ScanReadException(R.string.scan_error_status, response.status1, response.status2)
    }
    val data = response.blocks.firstOrNull() ?: return null
    if (data.size < 13) return null
    // iOS の toIntReversed(11, 12): 下位 11 番目 + 上位 12 番目 << 8
    return data[11].unsigned() + (data[12].unsigned() shl 8)
}

/// 履歴を取得する。途中で失敗した場合は null（iOS と同じ）。
internal fun jpICHistory(tag: FeliCaTagReading, count: Int): List<ResultHistory>? {
    val blockCount = count.coerceIn(1, jpICMaxHistoryBlocks)
    val blocks = mutableListOf<ByteArray>()
    try {
        for (start in 0 until blockCount step jpICBlocksPerRead) {
            val end = minOf(start + jpICBlocksPerRead, blockCount)
            val blockList = (start until end).map { byteArrayOf(0x80.toByte(), it.toByte()) }
            val response = tag.readWithoutEncryption(listOf(jpICServiceHistory), blockList)
            if (response.status1 != 0 || response.status2 != 0) return null
            blocks += response.blocks
        }
    } catch (e: ScanReadException) {
        return null
    }
    return blocks.mapNotNull(::parseJPICHistory)
}

/// 履歴 1 件（16 byte）を解析する。異常・空のデータは除外する。
internal fun parseJPICHistory(data: ByteArray): ResultHistory? {
    if (data.size != 16) return null
    if (data.all { it == 0.toByte() }) return null

    fun byteAt(index: Int): Int = data[index].unsigned()

    val rawDate = (byteAt(4) shl 8) or byteAt(5)
    val transactionId = (byteAt(13) shl 8) or byteAt(14)
    val balance = (byteAt(11) shl 8) or byteAt(10)
    val year = ((rawDate shr 9) and 0x7F) + 2000
    val month = (rawDate shr 5) and 0x0F
    val day = rawDate and 0x1F

    // 空データ（残高 0 かつ日付が 0 のもの）を除外する
    if (balance == 0 && year == 2000 && month == 0 && day == 0) return null

    // 不正な日付（月 0 など）は除外する。iOS は残すが、LocalDateTime では表現できないための既知の差異
    val date = runCatching { LocalDate.of(year, month, day).atStartOfDay() }.getOrNull() ?: return null

    return ResultHistory(
        processType = data[1].toUByte(),
        date = date,
        balance = balance.toDouble(),
        amount = null,
        lineIn = data[6].toUByte(),
        stationIn = data[7].toUByte(),
        lineOut = data[8].toUByte(),
        stationOut = data[9].toUByte(),
        transactionId = transactionId
    )
}

/// IDm から種別を判定する。一致しなければ空文字。
internal fun jpICCheckCardType(idm: String, lists: List<JPICCheckID>): String {
    fun wildcardMatch(value: String, pattern: String): Boolean =
        value.length == pattern.length && value.zip(pattern).all { (v, p) -> p == '.' || v == p }

    val maker = idm.take(4)
    val card = idm.drop(4).take(4)
    val mobile = idm.takeLast(4)

    for (entry in lists) {
        if (!wildcardMatch(maker, entry.maker)) continue
        val cardPattern = entry.card
        val mobilePattern = entry.mobile
        if (cardPattern != null) {
            if (wildcardMatch(card, cardPattern)) return entry.name
        } else if (mobilePattern != null) {
            if (wildcardMatch(mobile, mobilePattern)) return entry.name
        }
    }
    return ""
}
