package com.rs6apps.TransitICScanner

import java.time.DateTimeException
import java.time.LocalDateTime

internal fun decodeCardHistory(id: CardID, record: ByteArray): ResultHistory? {
    if (record.all { it == 0.toByte() }) return null
    val fields = when (id) {
        CardID.jpIC, CardID.jpIC_SAPICA, CardID.jpIC_icsca, CardID.jpIC_IruCa ->
            if (record.size == 16) JpICProtocol.history(record) else null
        CardID.jpOKICA -> if (record.size == 16) JpOKICAProtocol.history(record) else null
        CardID.krOneCard -> KrOneCardProtocol.history(record)
        else -> null
    } ?: return null
    val date = try {
        LocalDateTime.of(
            fields.getValue("year").toInt(), fields.getValue("month").toInt(),
            fields.getValue("day").toInt(), fields["hour"]?.toInt() ?: 0,
            fields["minute"]?.toInt() ?: 0, fields["second"]?.toInt() ?: 0
        )
    } catch (_: DateTimeException) {
        return null
    }
    val transaction = fields.getValue("transactionId")
    if (transaction > Int.MAX_VALUE || date.year < 1) return null
    return ResultHistory(
        processType = fields.getValue("processType").toUByte(),
        processType4 = fields["processType4"]?.toUInt(),
        date = date,
        balance = fields.getValue("balance").toDouble(),
        amount = fields["amount"]?.toDouble(),
        lineIn = (fields["lineIn"] ?: 0L).toUByte(),
        stationIn = (fields["stationIn"] ?: 0L).toUByte(),
        lineOut = (fields["lineOut"] ?: 0L).toUByte(),
        stationOut = (fields["stationOut"] ?: 0L).toUByte(),
        transactionId = transaction.toInt()
    )
}
