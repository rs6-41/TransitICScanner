package com.rs6apps.TransitICScanner

val krOneCard = CardInfo(
    logo = "krOneCard_tmoney",
    name = "cardList.krOneCard",
    sortName = "cardList.krOneCard.sortName",
    area = AreaType.kr,
    countryCode = listOf("kr"),
    prefectures = null,
    regionOption = null,
    description = "cardList.krOneCard.description",
    scannedDescription = "",
    searchWords = listOf(
        "info.krOneCard.cardName.t-money", "info.krOneCard.cardName.ezl", "info.krOneCard.cardName.reil_plus",
        "info.krOneCard.cardName.onepass", "info.krOneCard.cardName.wowpass", "cardList.krOneCard",
    ),
    scanOption = ScanOption(
        id = CardID.krOneCard,
        nameShort = "krOneCard.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso14443),
        felicaSystemCodes = null,
        historyCount = 20,
        currencyType = CurrencyType.krw,
        converter = ConverterType.krOneCard,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 10000.0,
        idm = "1041014985038535",
        type = "card.tmoney",
        history = listOf(
            ResultHistory(
                processType = 0x02u, date = sampleDay2, balance = 15000.0, amount = 10000.0, lineIn = 0x11u, stationIn = 0x11u,
                lineOut = 0x11u, stationOut = 0x11u, transactionId = 151),
            ResultHistory(
                processType = 0x01u, date = sampleDay3, balance = 10000.0, amount = 5000.0, lineIn = 0x11u, stationIn = 0x11u,
                lineOut = 0x11u, stationOut = 0x11u, transactionId = 152),
        )
    )
)
