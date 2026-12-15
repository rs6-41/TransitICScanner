package com.rs6apps.TransitICScanner

val jpDoCard = CardInfo(
    logo = "jpDoCard",
    name = "cardList.jpDoCard",
    sortName = "cardList.jpDoCard.sortName",
    area = AreaType.jp,
    countryCode = listOf("jp"),
    prefectures = listOf("Hokkaido"),
    regionOption = null,
    description = "cardList.jpDoCard.description",
    scannedDescription = "jpIC.scand.description",
    searchWords = listOf("locate.prefecture.Hokkaido"),
    scanOption = ScanOption(
        id = CardID.jpDoCard,
        nameShort = "jpDoCard.short",
        scanType = ScanType.nfc,
        pollingOption = setOf(PollingOption.iso18092),
        felicaSystemCodes = listOf("8DB6"),
        historyCount = 20,
        currencyType = CurrencyType.jpy,
        converter = ConverterType.jpDoCard
    ),
    information = null,
    sample = ResultSample(
        balance = 500.0,
        idm = "0112E09999B35A10",
        type = "card.DoCard",
        history = listOf(
            ResultHistory(
                processType = 0x08u,
                date = sampleDay2,
                balance = 1100.0,
                amount = null,
                lineIn = 0x11u,
                stationIn = 0x11u,
                lineOut = 0x11u,
                stationOut = 0x11u,
                transactionId = 151
            ),
            ResultHistory(
                processType = 0x02u,
                date = sampleDay3,
                balance = 500.0,
                amount = null,
                lineIn = 0x11u,
                stationIn = 0x11u,
                lineOut = 0x11u,
                stationOut = 0x11u,
                transactionId = 152
            ),
        )
    )
)
