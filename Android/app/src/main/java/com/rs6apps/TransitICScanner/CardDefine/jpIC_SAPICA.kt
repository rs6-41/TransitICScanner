package com.rs6apps.TransitICScanner

val jpIC_SAPICA = CardInfo(
    logo = "jpIC_SAPICA",
    name = "cardList.jpIC_SAPICA",
    sortName = "cardList.jpIC_SAPICA.sortName",
    area = AreaType.jp,
    countryCode = listOf("jp"),
    prefectures = listOf("Hokkaido"),
    regionOption = null,
    description = "cardList.jpIC_SAPICA.description",
    scannedDescription = "jpIC.scand.description",
    searchWords = listOf(
        "locate.prefecture.Hokkaido", "jp.sapporo", "さっぽろ", "card.SAPICA", "さぴか", "サッポロ", "サピカ", "sapporo", "hokkaido",
    ),
    scanOption = ScanOption(
        id = CardID.jpIC_SAPICA,
        nameShort = "jpIC_SAPICA.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("865E"),
        historyCount = 20,
        currencyType = CurrencyType.jpy,
        converter = ConverterType.jpIC
    ),
    information = null,
    sample = ResultSample(
        balance = 500.0,
        idm = "0112E0D1C2B35A10",
        type = "card.SAPICA",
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
