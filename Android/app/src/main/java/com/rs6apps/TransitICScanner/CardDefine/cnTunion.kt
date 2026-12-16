package com.rs6apps.TransitICScanner

val cnTunion = CardInfo(
    logo = "cnTunion_beijing",
    name = "cardList.cnTunion",
    sortName = "cardList.cnTunion.sortName",
    area = AreaType.cn,
    countryCode = listOf("cn", "hk", "mo"),
    prefectures = null,
    regionOption = null,
    description = "cardList.cnTunion.description",
    scannedDescription = "",
    searchWords = listOf("zhongguojiaotonglianhe"),
    scanOption = ScanOption(
        id = CardID.cnTunion,
        nameShort = "cnTunion.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso14443),
        felicaSystemCodes = null,
        historyCount = 20,
        currencyType = CurrencyType.rmb,
        converter = ConverterType.cnTunion,
        scrapingView = null
    ),
    information = null,
    sample = ResultSample(
        balance = 295.0,
        idm = "03104770012345678901",
        type = "上海公共交通卡",
        history = listOf(
            ResultHistory(
                processType = 0x02u,
                date = sampleDay2,
                balance = 300.0,
                amount = 100.0,
                lineIn = 0x11u,
                stationIn = 0x11u,
                lineOut = 0x11u,
                stationOut = 0x11u,
                transactionId = 151
            ),
            ResultHistory(
                processType = 0x04u,
                date = sampleDay3,
                balance = 295.0,
                amount = 15.0,
                lineIn = 0x11u,
                stationIn = 0x11u,
                lineOut = 0x11u,
                stationOut = 0x11u,
                transactionId = 152
            ),
        )
    )
)
