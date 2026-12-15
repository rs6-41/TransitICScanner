package com.rs6apps.TransitICScanner

val spEZLink = CardInfo(
    logo = "spEZLink",
    name = "cardList.spEZLink",
    sortName = "cardList.spEZLink",
    area = AreaType.sg,
    countryCode = listOf("sg"),
    prefectures = null,
    regionOption = null,
    description = "cardList.spEZLink.description",
    scannedDescription = "",
    searchWords = listOf("EZ-Link", "EZLink", "CEPAS"),
    scanOption = ScanOption(
        id = CardID.spEZLink,
        nameShort = "cardList.spEZLink",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso14443),
        felicaSystemCodes = null,
        historyCount = 32,
        currencyType = CurrencyType.sgd,
        converter = ConverterType.spEZLink,
        scrapingView = null
    ),
    information = null,
    sample = null
)
