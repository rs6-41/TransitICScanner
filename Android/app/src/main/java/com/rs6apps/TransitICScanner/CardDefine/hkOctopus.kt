package com.rs6apps.TransitICScanner

val hkOctopus = CardInfo(
    logo = "hkOctopus",
    name = "cardList.hkOctopus",
    sortName = "cardList.hkOctopus.sortName",
    area = AreaType.hk,
    countryCode = listOf("hk"),
    prefectures = null,
    regionOption = null,
    description = "cardList.hkOctopus.description",
    scannedDescription = "",
    searchWords = listOf("badatong", "baat3daat6tung1", "baatdaattung"),
    scanOption = ScanOption(
        id = CardID.hkOctopus,
        nameShort = "hkOctopus.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("8008"),
        historyCount = 0,
        currencyType = CurrencyType.hkd,
        converter = ConverterType.hkOctopus,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 300.0,
        idm = "012467574734EB05",
        type = "",
        history = listOf()
    )
)
