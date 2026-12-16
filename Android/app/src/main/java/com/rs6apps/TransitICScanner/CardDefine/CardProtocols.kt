package com.rs6apps.TransitICScanner

internal object TransitAPDU {
    fun encode(header: IntArray, payload: IntArray, le: Int): ByteArray? {
        if (header.size != 4 || payload.size > 255 || le !in 1..256) return null
        if (header.any { it !in 0..255 } || payload.any { it !in 0..255 }) return null
        val size = if (payload.isEmpty()) intArrayOf() else intArrayOf(payload.size)
        return (header + size + payload + le).map { it.toByte() }.toByteArray()
    }
}

internal object JpICProtocol {
    val balanceService: IntArray get() = intArrayOf(0x8B, 0x00)
    const val balanceStart = 0
    const val balanceCount = 1
    const val balanceBatch = 1
    val historyService: IntArray get() = intArrayOf(0x0F, 0x09)
    const val historyStart = 0
    const val historyCount = 20
    const val historyBatch = 10
    fun balanceBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, balanceCount)).map {
            byteArrayOf(0x80.toByte(), (balanceStart + it).toByte())
        }.chunked(balanceBatch)
    fun historyBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, historyCount)).map {
            byteArrayOf(0x80.toByte(), (historyStart + it).toByte())
        }.chunked(historyBatch)

    fun balance(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val balance = ((b[12].toLong() and 255L) * 256 + (b[11].toLong() and 255L))
        result["balance"] = balance
        return result
    }

    fun history(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val processType = (b[1].toLong() and 255L)
        result["processType"] = processType
        val packedDate = ((b[4].toLong() and 255L) * 256 + (b[5].toLong() and 255L))
        result["packedDate"] = packedDate
        val lineIn = (b[6].toLong() and 255L)
        result["lineIn"] = lineIn
        val stationIn = (b[7].toLong() and 255L)
        result["stationIn"] = stationIn
        val lineOut = (b[8].toLong() and 255L)
        result["lineOut"] = lineOut
        val stationOut = (b[9].toLong() and 255L)
        result["stationOut"] = stationOut
        val balance = ((b[11].toLong() and 255L) * 256 + (b[10].toLong() and 255L))
        result["balance"] = balance
        val transactionId = ((b[13].toLong() and 255L) * 256 + (b[14].toLong() and 255L))
        result["transactionId"] = transactionId
        result["year"] = 2000 + (packedDate shr 9)
        result["month"] = (packedDate shr 5) and 15L
        result["day"] = packedDate and 31L
        return result
    }
}

internal object JpNplusProtocol {
    val balanceService: IntArray get() = intArrayOf(0x8B, 0x40)
    const val balanceStart = 1
    const val balanceCount = 1
    const val balanceBatch = 1
    val historyService: IntArray get() = intArrayOf(0xCF, 0x80)
    const val historyStart = 0
    const val historyCount = 20
    const val historyBatch = 10
    fun balanceBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, balanceCount)).map {
            byteArrayOf(0x80.toByte(), (balanceStart + it).toByte())
        }.chunked(balanceBatch)
    fun historyBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, historyCount)).map {
            byteArrayOf(0x80.toByte(), (historyStart + it).toByte())
        }.chunked(historyBatch)

    fun balance(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val balance = ((b[6].toLong() and 255L) * 256 + (b[5].toLong() and 255L))
        result["balance"] = balance
        return result
    }

    fun history(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val packedDate = ((b[0].toLong() and 255L) * 256 + (b[1].toLong() and 255L))
        result["packedDate"] = packedDate
        val hour = (b[2].toLong() and 255L)
        result["hour"] = hour
        val minute = (b[3].toLong() and 255L)
        result["minute"] = minute
        val second = (b[4].toLong() and 255L)
        result["second"] = second
        val processType = (b[13].toLong() and 255L)
        result["processType"] = processType
        val balance = ((b[14].toLong() and 255L) * 256 + (b[15].toLong() and 255L))
        result["balance"] = balance
        result["year"] = 2000 + (packedDate shr 9)
        result["month"] = (packedDate shr 5) and 15L
        result["day"] = packedDate and 31L
        return result
    }
}

internal object JpOKICAProtocol {
    val historyService: IntArray get() = intArrayOf(0x8F, 0x02)
    const val historyStart = 0
    const val historyCount = 20
    const val historyBatch = 10
    fun historyBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, historyCount)).map {
            byteArrayOf(0x80.toByte(), (historyStart + it).toByte())
        }.chunked(historyBatch)

    fun history(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val processType4 = ((((b[0].toLong() and 255L) * 256 + (b[1].toLong() and 255L)) * 256 + (b[2].toLong() and 255L)) * 256 + (b[3].toLong() and 255L))
        result["processType4"] = processType4
        val processType = (b[1].toLong() and 255L)
        result["processType"] = processType
        val packedDate = ((b[4].toLong() and 255L) * 256 + (b[5].toLong() and 255L))
        result["packedDate"] = packedDate
        val lineIn = (b[6].toLong() and 255L)
        result["lineIn"] = lineIn
        val stationIn = (b[7].toLong() and 255L)
        result["stationIn"] = stationIn
        val lineOut = (b[8].toLong() and 255L)
        result["lineOut"] = lineOut
        val stationOut = (b[9].toLong() and 255L)
        result["stationOut"] = stationOut
        val balance = ((b[11].toLong() and 255L) * 256 + (b[10].toLong() and 255L))
        result["balance"] = balance
        val transactionId = ((b[13].toLong() and 255L) * 256 + (b[14].toLong() and 255L))
        result["transactionId"] = transactionId
        result["year"] = 2000 + (packedDate shr 9)
        result["month"] = (packedDate shr 5) and 15L
        result["day"] = packedDate and 31L
        return result
    }
}

internal object JpDoCardProtocol {
    val historyService: IntArray get() = intArrayOf(0x0F, 0x01)
    const val historyStart = 0
    const val historyCount = 20
    const val historyBatch = 1
    val issueService: IntArray get() = intArrayOf(0x4B, 0x00)
    const val issueStart = 0
    const val issueCount = 1
    const val issueBatch = 1
    fun historyBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, historyCount)).map {
            byteArrayOf(0x80.toByte(), (historyStart + it).toByte())
        }.chunked(historyBatch)
    fun issueBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, issueCount)).map {
            byteArrayOf(0x80.toByte(), (issueStart + it).toByte())
        }.chunked(issueBatch)

    fun balance(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val balance = ((b[14].toLong() and 255L) * 256 + (b[15].toLong() and 255L))
        result["balance"] = balance
        return result
    }

    fun history(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val month = (b[0].toLong() and 255L)
        result["month"] = month
        val day = (b[1].toLong() and 255L)
        result["day"] = day
        val lineIn = (b[2].toLong() and 255L)
        result["lineIn"] = lineIn
        val stationIn = (b[3].toLong() and 255L)
        result["stationIn"] = stationIn
        val dateRaw = ((b[4].toLong() and 255L) * 256 + (b[5].toLong() and 255L))
        result["dateRaw"] = dateRaw
        val lineOut = (b[6].toLong() and 255L)
        result["lineOut"] = lineOut
        val stationOut = (b[7].toLong() and 255L)
        result["stationOut"] = stationOut
        val transactionId = (b[11].toLong() and 255L)
        result["transactionId"] = transactionId
        val processType = (b[12].toLong() and 255L)
        result["processType"] = processType
        val balance = ((b[14].toLong() and 255L) * 256 + (b[15].toLong() and 255L))
        result["balance"] = balance
        return result
    }
}

internal object JpRapicaProtocol {
    val issueService: IntArray get() = intArrayOf(0x0B, 0x00)
    const val issueStart = 0
    const val issueCount = 1
    const val issueBatch = 1
    val attributeService: IntArray get() = intArrayOf(0x4B, 0x00)
    const val attributeStart = 0
    const val attributeCount = 2
    const val attributeBatch = 2
    val historyService: IntArray get() = intArrayOf(0x8F, 0x00)
    const val historyStart = 0
    const val historyCount = 16
    const val historyBatch = 8
    fun issueBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, issueCount)).map {
            byteArrayOf(0x80.toByte(), (issueStart + it).toByte())
        }.chunked(issueBatch)
    fun attributeBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, attributeCount)).map {
            byteArrayOf(0x80.toByte(), (attributeStart + it).toByte())
        }.chunked(attributeBatch)
    fun historyBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, historyCount)).map {
            byteArrayOf(0x80.toByte(), (historyStart + it).toByte())
        }.chunked(historyBatch)

    fun attribute(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val balance = ((b[4].toLong() and 255L) * 256 + (b[5].toLong() and 255L))
        result["balance"] = balance
        val premium = ((b[6].toLong() and 255L) * 256 + (b[7].toLong() and 255L))
        result["premium"] = premium
        return result
    }

    fun history(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val stamp = (((b[0].toLong() and 255L) * 256 + (b[1].toLong() and 255L)) * 256 + (b[2].toLong() and 255L))
        result["stamp"] = stamp
        val processType4 = ((((b[3].toLong() and 255L) * 256 + (b[4].toLong() and 255L)) * 256 + (b[5].toLong() and 255L)) * 256 + (b[6].toLong() and 255L))
        result["processType4"] = processType4
        val processType = (b[12].toLong() and 255L)
        result["processType"] = processType
        val balance = ((b[14].toLong() and 255L) * 256 + (b[15].toLong() and 255L))
        result["balance"] = balance
        val md = stamp shr 12
        val hm = stamp and 4095L
        result["month"] = md / 100
        result["hour"] = hm / 100
        result["day"] = md % 100
        result["minute"] = hm % 100
        return result
    }
}

internal object HkOctopusProtocol {
    val balanceService: IntArray get() = intArrayOf(0x17, 0x01)
    const val balanceStart = 0
    const val balanceCount = 1
    const val balanceBatch = 1
    fun balanceBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, balanceCount)).map {
            byteArrayOf(0x80.toByte(), (balanceStart + it).toByte())
        }.chunked(balanceBatch)

    fun balance(b: ByteArray): Map<String, Long>? {
        if (b.size < 4) return null
        val result = mutableMapOf<String, Long>()
        val raw = ((((b[0].toLong() and 255L) * 256 + (b[1].toLong() and 255L)) * 256 + (b[2].toLong() and 255L)) * 256 + (b[3].toLong() and 255L))
        result["raw"] = raw
        result["balanceTenths"] = if (raw >= 500) raw - 500 else 0L
        return result
    }
}

internal object IdKAIProtocol {
    val identityService: IntArray get() = intArrayOf(0x0B, 0x30)
    const val identityStart = 0
    const val identityCount = 1
    const val identityBatch = 1
    val balanceService: IntArray get() = intArrayOf(0x17, 0x10)
    const val balanceStart = 0
    const val balanceCount = 1
    const val balanceBatch = 1
    val historyService: IntArray get() = intArrayOf(0x0F, 0x20)
    const val historyStart = 0
    const val historyCount = 20
    const val historyBatch = 1
    fun identityBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, identityCount)).map {
            byteArrayOf(0x80.toByte(), (identityStart + it).toByte())
        }.chunked(identityBatch)
    fun balanceBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, balanceCount)).map {
            byteArrayOf(0x80.toByte(), (balanceStart + it).toByte())
        }.chunked(balanceBatch)
    fun historyBlocks(limit: Int): List<List<ByteArray>> =
        (0 until limit.coerceIn(0, historyCount)).map {
            byteArrayOf(0x80.toByte(), (historyStart + it).toByte())
        }.chunked(historyBatch)

    fun balance(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val balance = ((((b[3].toLong() and 255L) * 256 + (b[2].toLong() and 255L)) * 256 + (b[1].toLong() and 255L)) * 256 + (b[0].toLong() and 255L))
        result["balance"] = balance
        val lastAmount = ((((b[7].toLong() and 255L) * 256 + (b[6].toLong() and 255L)) * 256 + (b[5].toLong() and 255L)) * 256 + (b[4].toLong() and 255L))
        result["lastAmount"] = lastAmount
        val counter = (((b[13].toLong() and 255L) * 256 + (b[14].toLong() and 255L)) * 256 + (b[15].toLong() and 255L))
        result["counter"] = counter
        return result
    }

    fun history(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val timestamp = ((((b[0].toLong() and 255L) * 256 + (b[1].toLong() and 255L)) * 256 + (b[2].toLong() and 255L)) * 256 + (b[3].toLong() and 255L))
        result["timestamp"] = timestamp
        val rawAmount = ((((b[4].toLong() and 255L) * 256 + (b[5].toLong() and 255L)) * 256 + (b[6].toLong() and 255L)) * 256 + (b[7].toLong() and 255L))
        result["rawAmount"] = rawAmount
        val gate = ((b[8].toLong() and 255L) * 256 + (b[9].toLong() and 255L))
        result["gate"] = gate
        val processType = (b[12].toLong() and 255L)
        result["processType"] = processType
        val transactionId = (((b[13].toLong() and 255L) * 256 + (b[14].toLong() and 255L)) * 256 + (b[15].toLong() and 255L))
        result["transactionId"] = transactionId
        result["amount"] = if (processType == 1L) rawAmount else -rawAmount
        return result
    }
}

internal object CnTunionProtocol {
    val balanceHeader: IntArray get() = intArrayOf(0x80, 0x5C, 0x00, 0x02)
    val balancePayload: IntArray get() = intArrayOf()
    const val balanceLe = 4
    val selectHeader: IntArray get() = intArrayOf(0x00, 0xA4, 0x04, 0x00)
    val selectPayload: IntArray get() = intArrayOf(0xA0, 0x00, 0x00, 0x06, 0x32, 0x01, 0x01, 0x05)
    const val selectLe = 256
    val alternateHeader: IntArray get() = intArrayOf(0x00, 0xA4, 0x04, 0x00)
    val alternatePayload: IntArray get() = intArrayOf(0xA0, 0x00, 0x00, 0x06, 0x32, 0x01, 0x01, 0x06)
    const val alternateLe = 256
    val directoryHeader: IntArray get() = intArrayOf(0x00, 0xA4, 0x04, 0x00)
    val directoryPayload: IntArray get() = intArrayOf(0x32, 0x50, 0x41, 0x59, 0x2E, 0x53, 0x59, 0x53, 0x2E, 0x44, 0x44, 0x46, 0x30, 0x31)
    const val directoryLe = 256
    val managementHeader: IntArray get() = intArrayOf(0x00, 0xB0, 0x97, 0x00)
    val managementPayload: IntArray get() = intArrayOf()
    const val managementLe = 60
    val transactionHeader: IntArray get() = intArrayOf(0x00, 0xB2, 0x01, 0xC4)
    val transactionPayload: IntArray get() = intArrayOf()
    const val transactionLe = 256
    val tripHeader: IntArray get() = intArrayOf(0x00, 0xB2, 0x01, 0xF4)
    val tripPayload: IntArray get() = intArrayOf()
    const val tripLe = 256

    fun transaction(b: ByteArray): Map<String, Long>? {
        if (b.size < 23) return null
        val result = mutableMapOf<String, Long>()
        val sequence = ((b[0].toLong() and 255L) * 256 + (b[1].toLong() and 255L))
        result["sequence"] = sequence
        val rawAmount = ((((b[5].toLong() and 255L) * 256 + (b[6].toLong() and 255L)) * 256 + (b[7].toLong() and 255L)) * 256 + (b[8].toLong() and 255L))
        result["rawAmount"] = rawAmount
        val processType = (b[9].toLong() and 255L)
        result["processType"] = processType
        val year = (((b[16].toLong() and 255L) / 16 * 10 + (b[16].toLong() and 255L) % 16) * 100 + ((b[17].toLong() and 255L) / 16 * 10 + (b[17].toLong() and 255L) % 16))
        result["year"] = year
        val month = ((b[18].toLong() and 255L) / 16 * 10 + (b[18].toLong() and 255L) % 16)
        result["month"] = month
        val day = ((b[19].toLong() and 255L) / 16 * 10 + (b[19].toLong() and 255L) % 16)
        result["day"] = day
        val hour = ((b[20].toLong() and 255L) / 16 * 10 + (b[20].toLong() and 255L) % 16)
        result["hour"] = hour
        val minute = ((b[21].toLong() and 255L) / 16 * 10 + (b[21].toLong() and 255L) % 16)
        result["minute"] = minute
        val second = ((b[22].toLong() and 255L) / 16 * 10 + (b[22].toLong() and 255L) % 16)
        result["second"] = second
        result["transactionId"] = 100000 + sequence
        result["amountCents"] = if (processType == 6L || processType == 9L) -rawAmount else (if (processType == 1L || processType == 2L) rawAmount else 0L)
        return result
    }

    fun trip(b: ByteArray): Map<String, Long>? {
        if (b.size < 48) return null
        val result = mutableMapOf<String, Long>()
        val processType = (b[0].toLong() and 255L)
        result["processType"] = processType
        val tripId = ((b[1].toLong() and 255L) * 256 + (b[2].toLong() and 255L))
        result["tripId"] = tripId
        val rawAmount = ((((b[17].toLong() and 255L) * 256 + (b[18].toLong() and 255L)) * 256 + (b[19].toLong() and 255L)) * 256 + (b[20].toLong() and 255L))
        result["rawAmount"] = rawAmount
        val balanceCentsBits = ((((b[21].toLong() and 255L) * 256 + (b[22].toLong() and 255L)) * 256 + (b[23].toLong() and 255L)) * 256 + (b[24].toLong() and 255L))
        val balanceCents = if (balanceCentsBits >= 2147483648) balanceCentsBits - 4294967296 else balanceCentsBits
        result["balanceCents"] = balanceCents
        val year = (((b[25].toLong() and 255L) / 16 * 10 + (b[25].toLong() and 255L) % 16) * 100 + ((b[26].toLong() and 255L) / 16 * 10 + (b[26].toLong() and 255L) % 16))
        result["year"] = year
        val month = ((b[27].toLong() and 255L) / 16 * 10 + (b[27].toLong() and 255L) % 16)
        result["month"] = month
        val day = ((b[28].toLong() and 255L) / 16 * 10 + (b[28].toLong() and 255L) % 16)
        result["day"] = day
        val hour = ((b[29].toLong() and 255L) / 16 * 10 + (b[29].toLong() and 255L) % 16)
        result["hour"] = hour
        val minute = ((b[30].toLong() and 255L) / 16 * 10 + (b[30].toLong() and 255L) % 16)
        result["minute"] = minute
        val second = ((b[31].toLong() and 255L) / 16 * 10 + (b[31].toLong() and 255L) % 16)
        result["second"] = second
        result["transactionId"] = 200000 + tripId
        result["amountCents"] = if (processType == 4L || processType == 6L) -rawAmount else 0L
        return result
    }
}

internal object KrOneCardProtocol {
    val configHeader: IntArray get() = intArrayOf(0x00, 0xA4, 0x04, 0x00)
    val configPayload: IntArray get() = intArrayOf(0xA0, 0x00, 0x00, 0x04, 0x52, 0x00, 0x01)
    const val configLe = 256
    val fallbackHeader: IntArray get() = intArrayOf(0x00, 0xA4, 0x04, 0x00)
    val fallbackPayload: IntArray get() = intArrayOf(0xD4, 0x10, 0x00, 0x00, 0x03, 0x00, 0x01)
    const val fallbackLe = 256
    val balanceHeader: IntArray get() = intArrayOf(0x90, 0x4C, 0x00, 0x00)
    val balancePayload: IntArray get() = intArrayOf()
    const val balanceLe = 4
    val efTransHeader: IntArray get() = intArrayOf(0x00, 0xA4, 0x00, 0x0C)
    val efTransPayload: IntArray get() = intArrayOf(0x00, 0x03)
    const val efTransLe = 256
    val readHeader: IntArray get() = intArrayOf(0x00, 0xB2, 0x01, 0x24)
    val readPayload: IntArray get() = intArrayOf()
    const val readLe = 52

    fun balance(b: ByteArray): Map<String, Long>? {
        if (b.size < 4) return null
        val result = mutableMapOf<String, Long>()
        val balance = ((((b[0].toLong() and 255L) * 256 + (b[1].toLong() and 255L)) * 256 + (b[2].toLong() and 255L)) * 256 + (b[3].toLong() and 255L))
        result["balance"] = balance
        return result
    }

    fun history(b: ByteArray): Map<String, Long>? {
        if (b.size < 46) return null
        val result = mutableMapOf<String, Long>()
        val processType = (b[0].toLong() and 255L)
        result["processType"] = processType
        val balance = ((((b[2].toLong() and 255L) * 256 + (b[3].toLong() and 255L)) * 256 + (b[4].toLong() and 255L)) * 256 + (b[5].toLong() and 255L))
        result["balance"] = balance
        val transactionId = ((((b[6].toLong() and 255L) * 256 + (b[7].toLong() and 255L)) * 256 + (b[8].toLong() and 255L)) * 256 + (b[9].toLong() and 255L))
        result["transactionId"] = transactionId
        val amount = ((((b[10].toLong() and 255L) * 256 + (b[11].toLong() and 255L)) * 256 + (b[12].toLong() and 255L)) * 256 + (b[13].toLong() and 255L))
        result["amount"] = amount
        val year = (((b[26].toLong() and 255L) / 16 * 10 + (b[26].toLong() and 255L) % 16) * 100 + ((b[27].toLong() and 255L) / 16 * 10 + (b[27].toLong() and 255L) % 16))
        result["year"] = year
        val month = ((b[28].toLong() and 255L) / 16 * 10 + (b[28].toLong() and 255L) % 16)
        result["month"] = month
        val day = ((b[29].toLong() and 255L) / 16 * 10 + (b[29].toLong() and 255L) % 16)
        result["day"] = day
        val hour = ((b[30].toLong() and 255L) / 16 * 10 + (b[30].toLong() and 255L) % 16)
        result["hour"] = hour
        val minute = ((b[31].toLong() and 255L) / 16 * 10 + (b[31].toLong() and 255L) % 16)
        result["minute"] = minute
        val second = ((b[32].toLong() and 255L) / 16 * 10 + (b[32].toLong() and 255L) % 16)
        result["second"] = second
        return result
    }
}

internal object TwICashProtocol {
    val selectHeader: IntArray get() = intArrayOf(0x90, 0x5A, 0x00, 0x00)
    val selectPayload: IntArray get() = intArrayOf(0x11, 0x87, 0x16)
    const val selectLe = 256
    val numberHeader: IntArray get() = intArrayOf(0x90, 0xBD, 0x00, 0x00)
    val numberPayload: IntArray get() = intArrayOf(0x03, 0x00, 0x00, 0x00, 0x08, 0x00, 0x00)
    const val numberLe = 256
    val balanceHeader: IntArray get() = intArrayOf(0x90, 0x6C, 0x00, 0x00)
    val balancePayload: IntArray get() = intArrayOf(0x06)
    const val balanceLe = 256
    val recordsHeader: IntArray get() = intArrayOf(0x90, 0xBB, 0x00, 0x00)
    val recordsPayload: IntArray get() = intArrayOf(0x0D, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00)
    const val recordsLe = 256
    val moreHeader: IntArray get() = intArrayOf(0x90, 0xAF, 0x00, 0x00)
    val morePayload: IntArray get() = intArrayOf()
    const val moreLe = 256

    fun balance(b: ByteArray): Map<String, Long>? {
        if (b.size < 4) return null
        val result = mutableMapOf<String, Long>()
        val balanceBits = ((((b[3].toLong() and 255L) * 256 + (b[2].toLong() and 255L)) * 256 + (b[1].toLong() and 255L)) * 256 + (b[0].toLong() and 255L))
        val balance = if (balanceBits >= 2147483648) balanceBits - 4294967296 else balanceBits
        result["balance"] = balance
        return result
    }

    fun history(b: ByteArray): Map<String, Long>? {
        if (b.size < 51) return null
        val result = mutableMapOf<String, Long>()
        val year = (((b[4].toLong() and 255L) / 16 * 10 + (b[4].toLong() and 255L) % 16) * 100 + ((b[5].toLong() and 255L) / 16 * 10 + (b[5].toLong() and 255L) % 16))
        result["year"] = year
        val month = ((b[6].toLong() and 255L) / 16 * 10 + (b[6].toLong() and 255L) % 16)
        result["month"] = month
        val day = ((b[7].toLong() and 255L) / 16 * 10 + (b[7].toLong() and 255L) % 16)
        result["day"] = day
        val hour = ((b[8].toLong() and 255L) / 16 * 10 + (b[8].toLong() and 255L) % 16)
        result["hour"] = hour
        val minute = ((b[9].toLong() and 255L) / 16 * 10 + (b[9].toLong() and 255L) % 16)
        result["minute"] = minute
        val second = ((b[10].toLong() and 255L) / 16 * 10 + (b[10].toLong() and 255L) % 16)
        result["second"] = second
        val mappingCode = (((b[19].toLong() and 255L) * 256 + (b[20].toLong() and 255L)) * 256 + (b[21].toLong() and 255L))
        result["mappingCode"] = mappingCode
        val processType = (b[38].toLong() and 255L)
        result["processType"] = processType
        val rawAmount = (((((b[43].toLong() and 255L) / 16 * 10 + (b[43].toLong() and 255L) % 16) * 100 + ((b[44].toLong() and 255L) / 16 * 10 + (b[44].toLong() and 255L) % 16)) * 100 + ((b[45].toLong() and 255L) / 16 * 10 + (b[45].toLong() and 255L) % 16)) * 100 + ((b[46].toLong() and 255L) / 16 * 10 + (b[46].toLong() and 255L) % 16))
        result["rawAmount"] = rawAmount
        result["amount"] = if (processType <= 21 || processType == 72L || processType == 73L || processType == 81L || processType == 84L) -rawAmount else rawAmount
        return result
    }
}

internal object UsClipperProtocol {
    val selectHeader: IntArray get() = intArrayOf(0x90, 0x5A, 0x00, 0x00)
    val selectPayload: IntArray get() = intArrayOf(0x90, 0x11, 0xF2)
    const val selectLe = 256
    val settingsHeader: IntArray get() = intArrayOf(0x90, 0xF5, 0x00, 0x00)
    val settingsPayload: IntArray get() = intArrayOf(0x02)
    const val settingsLe = 256
    val readDataHeader: IntArray get() = intArrayOf(0x90, 0xBD, 0x00, 0x00)
    val readDataPayload: IntArray get() = intArrayOf(0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00)
    const val readDataLe = 256
    val readRecordsHeader: IntArray get() = intArrayOf(0x90, 0xBB, 0x00, 0x00)
    val readRecordsPayload: IntArray get() = intArrayOf(0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00)
    const val readRecordsLe = 256
    val valueHeader: IntArray get() = intArrayOf(0x90, 0x6C, 0x00, 0x00)
    val valuePayload: IntArray get() = intArrayOf(0x02)
    const val valueLe = 256
    val moreHeader: IntArray get() = intArrayOf(0x90, 0xAF, 0x00, 0x00)
    val morePayload: IntArray get() = intArrayOf()
    const val moreLe = 256
    const val balanceFile = 2
    const val chargeFile = 4
    const val tripFile = 14
    const val infoFile = 8
    const val identityFile = 1

    fun balance(b: ByteArray): Map<String, Long>? {
        if (b.size < 20) return null
        val result = mutableMapOf<String, Long>()
        val balanceCentsBits = ((b[18].toLong() and 255L) * 256 + (b[19].toLong() and 255L))
        val balanceCents = if (balanceCentsBits >= 32768) balanceCentsBits - 65536 else balanceCentsBits
        result["balanceCents"] = balanceCents
        return result
    }

    fun charge(b: ByteArray): Map<String, Long>? {
        if (b.size < 32) return null
        val result = mutableMapOf<String, Long>()
        val agency = ((b[2].toLong() and 255L) * 256 + (b[3].toLong() and 255L))
        result["agency"] = agency
        val timestamp = ((((b[4].toLong() and 255L) * 256 + (b[5].toLong() and 255L)) * 256 + (b[6].toLong() and 255L)) * 256 + (b[7].toLong() and 255L))
        result["timestamp"] = timestamp
        val amountCents = ((b[14].toLong() and 255L) * 256 + (b[15].toLong() and 255L))
        result["amountCents"] = amountCents
        return result
    }

    fun trip(b: ByteArray): Map<String, Long>? {
        if (b.size < 32) return null
        val result = mutableMapOf<String, Long>()
        val agency = ((b[2].toLong() and 255L) * 256 + (b[3].toLong() and 255L))
        result["agency"] = agency
        val fareCents = ((b[6].toLong() and 255L) * 256 + (b[7].toLong() and 255L))
        result["fareCents"] = fareCents
        val entry = ((((b[12].toLong() and 255L) * 256 + (b[13].toLong() and 255L)) * 256 + (b[14].toLong() and 255L)) * 256 + (b[15].toLong() and 255L))
        result["entry"] = entry
        val exit = ((((b[16].toLong() and 255L) * 256 + (b[17].toLong() and 255L)) * 256 + (b[18].toLong() and 255L)) * 256 + (b[19].toLong() and 255L))
        result["exit"] = exit
        val stationIn = ((b[20].toLong() and 255L) * 256 + (b[21].toLong() and 255L))
        result["stationIn"] = stationIn
        val stationOut = ((b[22].toLong() and 255L) * 256 + (b[23].toLong() and 255L))
        result["stationOut"] = stationOut
        val route = ((b[28].toLong() and 255L) * 256 + (b[29].toLong() and 255L))
        result["route"] = route
        val transport = ((b[30].toLong() and 255L) * 256 + (b[31].toLong() and 255L))
        result["transport"] = transport
        result["amountCents"] = -fareCents
        return result
    }
}

internal object SpEZLinkProtocol {
    val selectHeader: IntArray get() = intArrayOf(0x00, 0xA4, 0x00, 0x00)
    val selectPayload: IntArray get() = intArrayOf(0x40, 0x00)
    const val selectLe = 256
    val purseHeader: IntArray get() = intArrayOf(0x90, 0x32, 0x03, 0x00)
    val pursePayload: IntArray get() = intArrayOf()
    const val purseLe = 256
    val historyHeader: IntArray get() = intArrayOf(0x90, 0x32, 0x03, 0x00)
    val historyPayload: IntArray get() = intArrayOf(0x00)
    const val historyLe = 256
    val retryHeader: IntArray get() = intArrayOf(0x90, 0x32, 0x03, 0x00)
    val retryPayload: IntArray get() = intArrayOf()
    const val retryLe = 80

    fun balance(b: ByteArray): Map<String, Long>? {
        if (b.size < 62) return null
        val result = mutableMapOf<String, Long>()
        val balanceCentsBits = (((b[2].toLong() and 255L) * 256 + (b[3].toLong() and 255L)) * 256 + (b[4].toLong() and 255L))
        val balanceCents = if (balanceCentsBits >= 8388608) balanceCentsBits - 16777216 else balanceCentsBits
        result["balanceCents"] = balanceCents
        val count = (b[40].toLong() and 255L)
        result["count"] = count
        return result
    }

    fun history(b: ByteArray): Map<String, Long>? {
        if (b.size < 16) return null
        val result = mutableMapOf<String, Long>()
        val processType = (b[0].toLong() and 255L)
        result["processType"] = processType
        val amountCentsBits = (((b[1].toLong() and 255L) * 256 + (b[2].toLong() and 255L)) * 256 + (b[3].toLong() and 255L))
        val amountCents = if (amountCentsBits >= 8388608) amountCentsBits - 16777216 else amountCentsBits
        result["amountCents"] = amountCents
        val seconds = ((((b[4].toLong() and 255L) * 256 + (b[5].toLong() and 255L)) * 256 + (b[6].toLong() and 255L)) * 256 + (b[7].toLong() and 255L))
        result["seconds"] = seconds
        return result
    }
}
