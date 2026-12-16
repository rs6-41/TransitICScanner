package com.rs6apps.TransitICScanner

val jpRapica = CardInfo(
    logo = "jpRapica",
    name = "cardList.jpRapica",
    sortName = "cardList.jpRapica.sortName",
    area = AreaType.jp,
    countryCode = listOf("jp"),
    prefectures = listOf("Kagoshima"),
    regionOption = null,
    description = "cardList.jpRapica.description",
    scannedDescription = "jpRapica.scand.description",
    searchWords = listOf(
        "locate.prefecture.Kagoshima", "かごしま", "カゴシマ", "鹿児島", "kagoshima",
        "らぴか", "ラピカ", "Rapica", "いわさき", "いわさきICカード",
        "市電", "市バス", "南国交通", "JR九州バス",
    ),
    scanOption = ScanOption(
        id = CardID.jpRapica,
        nameShort = "jpRapica.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("9481", "8194"),
        historyCount = 16,
        currencyType = CurrencyType.jpy,
        converter = ConverterType.jpRapica,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 1750.0,
        idm = "0102030405060708",
        type = "",
        history = listOf(
            ResultHistory(
                processType = 0x41u, processType4 = 0x101E8610u, date = sampleDay3, balance = 1750.0, amount = null,
                lineIn = 0u, stationIn = 0u, lineOut = 0u, stationOut = 0u, transactionId = 0),
            ResultHistory(
                processType = 0x30u, processType4 = 0x101E8530u, date = sampleDay3, balance = 1910.0, amount = null,
                lineIn = 0u, stationIn = 0u, lineOut = 0u, stationOut = 0u, transactionId = 0),
            ResultHistory(
                processType = 0x40u, processType4 = 0x10000000u, date = sampleDay2, balance = 2750.0, amount = null,
                lineIn = 0u, stationIn = 0u, lineOut = 0u, stationOut = 0u, transactionId = 0),
        )
    )
)
