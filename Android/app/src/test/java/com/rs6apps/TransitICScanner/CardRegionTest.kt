package com.rs6apps.TransitICScanner

import org.junit.Assert.*
import org.junit.Test

class CardRegionTest {
    @Test
    fun regionsContainEachCardOnce() {
        val sections = regionLists.flatMap { listOfNotNull(it.first, it.second) }
        val cards = sections.flatMap { cardsByRegion.getValue(it) }
        assertEquals(relCards.size, cards.size)
        assertEquals(relCards.toSet(), cards.toSet())
        assertEquals(listOf(5, 7, 2, 1), sections.map { cardsByRegion.getValue(it).size })
        assertTrue(jpIC in cardsByRegion.getValue(RegionType.eastAsia))
        assertEquals(jpOKICA, cardsByRegion.getValue(RegionType.japanLocal).last())
    }
}
