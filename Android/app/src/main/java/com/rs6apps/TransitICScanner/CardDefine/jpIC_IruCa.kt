package com.rs6apps.TransitICScanner

val jpIC_IruCa = CardInfo(
    logo = "jpIC_iruca",
    name = "cardList.jpIC_IruCa",
    sortName = "cardList.jpIC_IruCa.sortName",
    area = AreaType.jp,
    countryCode = listOf("jp"),
    prefectures = listOf("Kagawa"),
    regionOption = null,
    description = "cardList.jpIC_IruCa.description",
    scannedDescription = "jpIC.scand.description",
    searchWords = listOf(
        "locate.prefecture.Kagawa", "かがわ", "card.IruCa", "いるか", "card.company.kotoden", "カガワ", "イルカ", "iruka", "kagawa",
        "ことでん", "高松琴平",
    ),
    scanOption = ScanOption(
        id = CardID.jpIC_IruCa,
        nameShort = "jpIC_IruCa.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("DE80"),
        historyCount = 20,
        currencyType = CurrencyType.jpy,
        converter = ConverterType.jpIC
    ),
    information = null,
    sample = ResultSample(
        balance = 500.0,
        idm = "0112E1232B35A10",
        type = "card.IruCa",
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
