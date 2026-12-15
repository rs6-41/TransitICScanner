package com.rs6apps.TransitICScanner

import java.time.LocalDateTime

val sampleDay1 = LocalDateTime.of(2025, 12, 29, 10, 32)
val sampleDay2 = LocalDateTime.of(2025, 12, 29, 19, 21)
val sampleDay3 = LocalDateTime.of(2026, 1, 3, 12, 58)

data class ResultSample(
    val balance: Double,
    val idm: String,
    val type: String,
    val history: List<ResultHistory>
)

data class ResultHistory(
    val processType: UByte? = null,
    val processType4: UInt? = null,
    val date: LocalDateTime,
    val balance: Double,
    val amount: Double?,
    val lineIn: UByte,
    val stationIn: UByte,
    val lineOut: UByte,
    val stationOut: UByte,
    val transactionId: Int,
    val mappingID: String = "",
    val responseOrder: Int? = null
)
