package com.rs6apps.TransitICScanner

val jpIC_icsca = CardInfo(
    logo = "jpIC_icsca",
    name = "cardList.jpIC_icsca",
    sortName = "cardList.jpIC_icsca.sortName",
    area = AreaType.jp,
    countryCode = listOf("jp"),
    prefectures = listOf("Miyagi"),
    regionOption = null,
    description = "cardList.jpIC_icsca.description",
    scannedDescription = "jpIC.scand.description",
    searchWords = listOf("locate.prefecture.Miyagi", "いくすか", "card.icsca", "いくすか", "仙台", "sendai", "せんだい"),
    scanOption = ScanOption(
        id = CardID.jpIC_icsca,
        nameShort = "jpIC_icsca.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("0003"),
        historyCount = 20,
        currencyType = CurrencyType.jpy,
        converter = ConverterType.jpIC
    ),
    information = null,
    sample = ResultSample(
        balance = 500.0,
        idm = "0112E0D1C4B93A10",
        type = "card.icsca",
        history = listOf(
            ResultHistory(
                processType = 0x02u, date = sampleDay2, balance = 1100.0, amount = null, lineIn = 0x11u, stationIn = 0x11u,
                lineOut = 0x11u, stationOut = 0x11u, transactionId = 151),
            ResultHistory(
                processType = 0x16u, date = sampleDay3, balance = 500.0, amount = null, lineIn = 0x11u, stationIn = 0x11u,
                lineOut = 0x11u, stationOut = 0x11u, transactionId = 152),
        )
    )
)
