package com.rs6apps.TransitICScanner

enum class RegionType(val title: Int) {
    eastAsia(R.string.region_east_asia),
    japanLocal(R.string.region_japan_local),
    southEastAsia(R.string.region_south_east_asia),
    northAmerica(R.string.region_north_america)
}

data class RegionList(val first: RegionType, val second: RegionType? = null)

val regionLists = listOf(
    RegionList(RegionType.eastAsia, RegionType.japanLocal),
    RegionList(RegionType.southEastAsia),
    RegionList(RegionType.northAmerica)
)

fun AreaType.region(): RegionType = when (this) {
    AreaType.jp -> RegionType.japanLocal
    AreaType.cn, AreaType.hk, AreaType.kr, AreaType.tw -> RegionType.eastAsia
    AreaType.sg, AreaType.id -> RegionType.southEastAsia
    AreaType.us -> RegionType.northAmerica
}

private val areaOrder = listOf(AreaType.kr, AreaType.tw, AreaType.cn, AreaType.jp, AreaType.hk, AreaType.id, AreaType.sg, AreaType.us)
private val prefectureOrder = listOf("Hokkaido", "Miyagi", "Kagawa", "Nagasaki", "Kagoshima", "Okinawa")

val cardsByRegion = relCards.groupBy { it.regionOption ?: it.area.region() }.mapValues { (region, cards) ->
    if (region == RegionType.japanLocal) {
        cards.sortedBy { prefectureOrder.indexOf(it.prefectures?.firstOrNull()) }
    } else {
        cards.sortedBy { areaOrder.indexOf(it.area) }
    }
}
