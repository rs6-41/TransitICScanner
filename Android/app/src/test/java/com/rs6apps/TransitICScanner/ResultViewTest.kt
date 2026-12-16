package com.rs6apps.TransitICScanner

import org.junit.Assert.*
import org.junit.Test

class ResultViewTest {
    @Test
    fun sampleShowsNewestFirstWithBalanceChanges() {
        val rows = requireNotNull(jpIC.sample).historyRows()
        assertEquals(listOf(152, 151, 150), rows.map { it.first.transactionId })
        assertEquals(listOf(-401.0, 500.0, 1000.0), rows.map { it.second })
    }
}
