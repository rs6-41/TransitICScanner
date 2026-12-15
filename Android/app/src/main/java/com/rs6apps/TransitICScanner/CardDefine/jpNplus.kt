package com.rs6apps.TransitICScanner

val jpNplus = CardInfo(
    logo = "jpNplus",
    name = "cardList.jpNplus",
    sortName = "cardList.jpNplus.sortName",
    area = AreaType.jp,
    countryCode = listOf("jp"),
    prefectures = listOf("Nagasaki"),
    regionOption = null,
    description = "cardList.jpNplus.description",
    scannedDescription = "jpIC.scand.description",
    searchWords = listOf("locate.prefecture.Nagasaki", "ながさき", "ナガサキ", "nagasaki", "Tカード", "県営バス"),
    scanOption = ScanOption(
        id = CardID.jpNplus,
        nameShort = "jpNplus.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("93EC"),
        historyCount = 20,
        currencyType = CurrencyType.jpy,
        converter = ConverterType.jpNplus,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 2300.0,
        idm = "01100A9183740114",
        type = "",
        history = listOf(
            ResultHistory(
                processType = 0x50u, date = sampleDay2, balance = 1500.0, amount = null, lineIn = 0x11u, stationIn = 0x11u,
                lineOut = 0x11u, stationOut = 0x11u, transactionId = 151),
            ResultHistory(
                processType = 0x50u, date = sampleDay2, balance = 2500.0, amount = null, lineIn = 0x11u, stationIn = 0x11u,
                lineOut = 0x11u, stationOut = 0x11u, transactionId = 152),
            ResultHistory(
                processType = 0x40u, date = sampleDay3, balance = 2300.0, amount = null, lineIn = 0x11u, stationIn = 0x11u,
                lineOut = 0x11u, stationOut = 0x11u, transactionId = 153),
        )
    )
)
