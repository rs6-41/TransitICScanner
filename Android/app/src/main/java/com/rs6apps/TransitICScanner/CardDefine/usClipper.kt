package com.rs6apps.TransitICScanner

val usClipper = CardInfo(
    logo = "usClipper",
    name = "cardList.usClipper",
    sortName = "cardList.usClipper.sortName",
    area = AreaType.us,
    countryCode = listOf("us"),
    prefectures = listOf("CA"),
    regionOption = null,
    description = "cardList.usClipper.description",
    scannedDescription = "",
    searchWords = listOf(
        "clipper", "くりっぱー", "クリッパー", "サンフランシスコ", "san francisco",
        "bay area", "california", "BART", "Muni", "Caltrain",
    ),
    scanOption = ScanOption(
        id = CardID.usClipper,
        nameShort = "usClipper.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso14443),
        felicaSystemCodes = null,
        historyCount = 20,
        currencyType = CurrencyType.usd,
        converter = ConverterType.usClipper,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 12.5,
        idm = "04A1B2C3D4E5F6",
        type = "",
        history = listOf(
            ResultHistory(
                processType = 0x02u, processType4 = 0x00040061u, date = sampleDay3, balance = 12.5, amount = -2.85,
                lineIn = 0u, stationIn = 0u, lineOut = 0u, stationOut = 0u, transactionId = 2),
            ResultHistory(
                processType = 0x01u, processType4 = 0x00040000u, date = sampleDay2, balance = 15.35, amount = 20.0,
                lineIn = 0u, stationIn = 0u, lineOut = 0u, stationOut = 0u, transactionId = 1),
        )
    )
)
