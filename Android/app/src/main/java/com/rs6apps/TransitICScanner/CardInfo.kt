package com.rs6apps.TransitICScanner

import androidx.compose.runtime.*

data class CardInfo(
    val logo: String,
    val name: String,
    val sortName: String,
    val area: AreaType,
    val countryCode: List<String>,
    val prefectures: List<String>?,
    val regionOption: RegionType?,
    val description: String?,
    val scannedDescription: String,
    val searchWords: List<String>,
    val scanOption: ScanOption,
    val information: AnyView?,
    val sample: ResultSample?
)

typealias AnyView = @Composable () -> Unit

enum class AreaType { jp, cn, hk, tw, kr, us, id, sg }
enum class RegionType { eastAsia, southEastAsia }
enum class CardID {
    jpIC,
    cnTunion,
    hkOctopus,
    twICash,
    krOneCard,
    jpIC_icsca,
    jpDoCard,
    jpOKICA,
    jpIC_SAPICA,
    jpIC_IruCa,
    jpRapica,
    jpNplus,
    usClipper,
    idKAI,
    spEZLink
}
enum class ScanType { nfc }
enum class PollingOption { iso18092, iso14443 }
enum class CurrencyType { jpy, rmb, hkd, ntd, krw, usd, idr, sgd }
enum class ConverterType {
    jpIC,
    cnTunion,
    hkOctopus,
    twICash,
    krOneCard,
    jpDoCard,
    jpOKICA,
    jpRapica,
    jpNplus,
    usClipper,
    idKAI,
    spEZLink
}

data class ScanOption(
    val id: CardID,
    val nameShort: String,
    val scanType: ScanType,
    val pollingOption: Set<PollingOption>,
    val felicaSystemCodes: List<String>?,
    val url: java.net.URL? = null,
    val historyCount: Int,
    val currencyType: CurrencyType,
    val converter: ConverterType,
    val scrapingView: (() -> AnyView)? = null
) {
    val name: String get() = id.name
}
