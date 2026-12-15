package com.rs6apps.TransitICScanner

val twICash = CardInfo(
    logo = "twICash",
    name = "cardList.twICash",
    sortName = "cardList.twICash.sortName",
    area = AreaType.tw,
    countryCode = listOf("tw"),
    prefectures = null,
    regionOption = null,
    description = "cardList.twICash.description",
    scannedDescription = "twICash.scand.description",
    searchWords = listOf("cardList.area.tw", "aijinka", "ㄞˋㄐㄧㄣㄎㄚˇ"),
    scanOption = ScanOption(
        id = CardID.twICash,
        nameShort = "twICash.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso14443),
        felicaSystemCodes = null,
        historyCount = 20,
        currencyType = CurrencyType.ntd,
        converter = ConverterType.twICash,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 980.0,
        idm = "7311235747421931",
        type = "",
        history = listOf(
            ResultHistory(
                processType = 0x00u, date = sampleDay2, balance = 1000.0, amount = 500.0, lineIn = 0x11u, stationIn = 0x11u,
                lineOut = 0x11u, stationOut = 0x11u, transactionId = 151, mappingID = "THR"),
            ResultHistory(
                processType = 0x00u, date = sampleDay3, balance = 980.0, amount = 20.0, lineIn = 0x11u, stationIn = 0x11u,
                lineOut = 0x11u, stationOut = 0x11u, transactionId = 152, mappingID = "TRT"),
        )
    )
)
