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

enum class AreaType { jp }
enum class RegionType { eastAsia }
enum class CardID { jpIC }
enum class ScanType { nfc }
enum class PollingOption { iso18092 }
enum class CurrencyType { jpy }
enum class ConverterType { jpIC }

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
    val scrapingView: (() -> AnyView)?
) {
    val name: String get() = id.name
}
