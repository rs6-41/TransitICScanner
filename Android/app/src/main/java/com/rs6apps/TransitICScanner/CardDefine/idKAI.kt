package com.rs6apps.TransitICScanner

val idKAI = CardInfo(
    logo = "idKAI",
    name = "cardList.idKAI",
    sortName = "cardList.idKAI.sortName",
    area = AreaType.id,
    countryCode = listOf("id"),
    prefectures = listOf("Jakarta"),
    regionOption = RegionType.southEastAsia,
    description = "cardList.idKAI.description",
    scannedDescription = "idKAI.scand.description",
    searchWords = listOf("KAI", "Commuter", "Kartu Multi Trip", "KMT", "Jakarta", "Indonesia"),
    scanOption = ScanOption(
        id = CardID.idKAI,
        nameShort = "idKAI.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("90B7"),
        historyCount = 20,
        currencyType = CurrencyType.idr,
        converter = ConverterType.idKAI,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 4000.0,
        idm = "0127FFFFFFFF6EAB",
        type = "card.idKAI",
        history = listOf()
    )
)
