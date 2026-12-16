package com.rs6apps.TransitICScanner

val jpIC = CardInfo(
    logo = "jpIC_suica",
    name = "cardList.jpIC",
    sortName = "cardList.jpIC.sortName",
    area = AreaType.jp,
    countryCode = listOf("jp"),
    prefectures = null,
    regionOption = RegionType.eastAsia,
    description = "cardList.jpIC.description",
    scannedDescription = "jpIC.scand.description",
    searchWords = listOf(
        "card.suica", "jpIC_suica", "card.pasmo", "card.icoca", "card.toica", "card.nimoca", "card.manaca", "すいか",
        "ぱすも", "いこか", "といか", "にもか", "まなか", "はやかけん", "info.jpIC.cardName.welcome_suica",
        "info.jpIC.cardName.tourist_pasmo", "cardList.area.jp", "card.company.jr", "じぇーあーる", "にほん", "スイカ", "パスモ", "イコカ",
        "トイカ", "ニモカ", "マナカ", "ハヤカケン", "suika", "pasumo", "ikoka", "toika", "nimoka", "manaka",
    ),
    scanOption = ScanOption(
        id = CardID.jpIC,
        nameShort = "jpIC.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("0003"),
        historyCount = 20,
        currencyType = CurrencyType.jpy,
        converter = ConverterType.jpIC,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 1099.0,
        idm = "0112031212345678",
        type = "card.suica",
        history = listOf(
            ResultHistory(
                processType = 0x19u, date = sampleDay1, balance = 1000.0, amount = null, lineIn = 0x00u, stationIn = 0x00u,
                lineOut = 0x00u, stationOut = 0x00u, transactionId = 150),
            ResultHistory(
                processType = 0x02u, date = sampleDay2, balance = 1500.0, amount = null, lineIn = 0x03u, stationIn = 0x0Du,
                lineOut = 0x00u, stationOut = 0x00u, transactionId = 151),
            ResultHistory(
                processType = 0x16u, date = sampleDay3, balance = 1099.0, amount = null, lineIn = 0x03u, stationIn = 0x0Du,
                lineOut = 0x25u, stationOut = 0x07u, transactionId = 152),
        )
    )
)
