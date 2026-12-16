package com.rs6apps.TransitICScanner

val jpOKICA = CardInfo(
    logo = "jpOKICA",
    name = "cardList.jpOKICA",
    sortName = "cardList.jpOKICA.sortName",
    area = AreaType.jp,
    countryCode = listOf("jp"),
    prefectures = listOf("Okinawa"),
    regionOption = null,
    description = "cardList.jpOKICA.description",
    scannedDescription = "jpIC.scand.description",
    searchWords = listOf("card.OKICA", "おきか", "オキカ", "ゆいレール", "那覇", "琉球"),
    scanOption = ScanOption(
        id = CardID.jpOKICA,
        nameShort = "jpOKICA.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("8FC1"),
        historyCount = 20,
        currencyType = CurrencyType.jpy,
        converter = ConverterType.jpOKICA,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 1200.0,
        idm = "0405820A9A93CDEF",
        type = "card.OKICA",
        history = listOf(
            ResultHistory(
                processType = 0x01u, processType4 = 0x16010002u, date = sampleDay2, balance = 1200.0, amount = null,
                lineIn = 0x00u, stationIn = 0x00u, lineOut = 0x00u, stationOut = 0x00u, transactionId = 152
            ),
            ResultHistory(
                processType = 0x01u, processType4 = 0x08020000u, date = sampleDay1, balance = 1500.0, amount = null,
                lineIn = 0x00u, stationIn = 0x00u, lineOut = 0x00u, stationOut = 0x00u, transactionId = 151
            ),
        )
    )
)
