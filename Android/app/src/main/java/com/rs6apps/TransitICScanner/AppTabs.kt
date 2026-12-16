package com.rs6apps.TransitICScanner

import android.content.Context
import android.content.ContextWrapper
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.CreditCard
import androidx.compose.material.icons.rounded.History
import androidx.compose.material.icons.rounded.Settings
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationRail
import androidx.compose.material3.NavigationRailItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextOverflow
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver

// iOS の TabView（スキャン / 履歴 / 設定）に対応する。開発用のツールタブはこのアプリでは出さない。
enum class AppTab(val label: Int, val icon: ImageVector) {
    Scan(R.string.tab_scan, Icons.Rounded.CreditCard),
    History(R.string.tab_history, Icons.Rounded.History),
    Settings(R.string.tab_setting, Icons.Rounded.Settings)
}

// 幅 600dp 以上（タブレット・折りたたみ展開時など）は画面左のレールに切り替える。
// 幅の閾値は HarmonyOS 版の Tabs と揃えている。
private const val wideScreenMinWidthDp = 600

// アプリバーはこの画面が1つだけ持つ。
// - スキャンタブで地域を開いたときは地域名と戻る操作
// - カードの結果画面を開いたときは表示名・戻る・完了（結果画面の内容は ResultView が持つ）
//
// カードをタップすると読み取りを開始する（iOS の ListButton の ScanningButton に相当）。
// 「サンプル」ボタンは従来どおりサンプルの結果を開く。
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AppTabs(modifier: Modifier = Modifier) {
    var selected by rememberSaveable { mutableStateOf(AppTab.Scan) }
    var selectedRegionType by rememberSaveable { mutableStateOf<RegionType?>(null) }
    var openedResult by remember { mutableStateOf<ResultSample?>(null) }
    val isWide = LocalConfiguration.current.screenWidthDp >= wideScreenMinWidthDp

    val region = regionLists.find { it.first == selectedRegionType }
    val showsScan = selected == AppTab.Scan
    val showsResult = openedResult != null && showsScan

    // 結果画面の表示名。結果を開き直すたびに種類名から始まる。
    var resultName by remember(openedResult) { mutableStateOf(openedResult?.displayType().orEmpty()) }

    // 読み取り（NFC）。画面を離れる・一時停止するときは止める。
    val context = LocalContext.current
    val activity = remember(context) { context.findComponentActivity() }
    val scanner = remember { NFCScanner() }
    val scanning by scanner.isScanning.collectAsState()
    val scanError by scanner.scanError.collectAsState()
    val scanMessage by scanner.alertMessage.collectAsState()
    val scanResult by scanner.result.collectAsState()
    val cardNames = relCards.associate { it.scanOption.name to it.displayName() }
    // iOS の scan.message は nameShort を使う
    val cardShortNames = relCards.associate { it.scanOption.name to it.shortName() }

    DisposableEffect(activity) {
        val owner = activity ?: return@DisposableEffect onDispose {}
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_PAUSE) scanner.cancel()
        }
        owner.lifecycle.addObserver(observer)
        onDispose {
            owner.lifecycle.removeObserver(observer)
            scanner.cancel()
        }
    }

    LaunchedEffect(scanResult) {
        val result = scanResult ?: return@LaunchedEffect
        openedResult = result.toResultSample()
        scanner.clearResult()
    }

    val goBackToRegions: () -> Unit = { selectedRegionType = null }
    val closeResult: () -> Unit = { openedResult = null }
    BackHandler(enabled = showsScan && !showsResult && region != null, onBack = goBackToRegions)
    BackHandler(enabled = showsResult, onBack = closeResult)

    val onCardSelected: (String) -> Unit = { id ->
        val card = relCards.find { it.scanOption.name == id }
        if (card != null && activity != null) {
            scanner.readerSetup(activity, card.scanOption, cardShortNames[id].orEmpty())
        }
    }
    val onSampleSelected: (String) -> Unit = { id ->
        openedResult = relCards.find { it.scanOption.name == id }?.let { card ->
            card.sample ?: ResultSample(0.0, "0000000000000000", cardNames[id].orEmpty(), emptyList())
        }
    }

    val titleRes = if (showsScan) region?.first?.title ?: R.string.card_list_title else selected.label
    val result = openedResult

    Scaffold(
        modifier = modifier,
        topBar = {
            if (result != null && showsScan) {
                TopAppBar(
                    title = {
                        Text(
                            resultName.ifBlank { result.displayType() },
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                    },
                    navigationIcon = {
                        IconButton(onClick = closeResult) {
                            Icon(Icons.AutoMirrored.Rounded.ArrowBack, stringResource(R.string.back))
                        }
                    },
                    actions = {
                        IconButton(onClick = closeResult) {
                            Icon(Icons.Rounded.Check, stringResource(R.string.result_done))
                        }
                    }
                )
            } else {
                TopAppBar(
                    title = {
                        Text(stringResource(titleRes), maxLines = 1, overflow = TextOverflow.Ellipsis)
                    },
                    navigationIcon = {
                        if (showsScan && region != null) {
                            IconButton(onClick = goBackToRegions) {
                                Icon(Icons.AutoMirrored.Rounded.ArrowBack, stringResource(R.string.back))
                            }
                        }
                    }
                )
            }
        },
        bottomBar = {
            if (!isWide) {
                NavigationBar {
                    AppTab.entries.forEach { tab ->
                        NavigationBarItem(
                            selected = selected == tab,
                            onClick = { selected = tab },
                            icon = { Icon(tab.icon, contentDescription = null) },
                            label = { Text(stringResource(tab.label)) }
                        )
                    }
                }
            }
        }
    ) { padding ->
        Row(Modifier.fillMaxSize().padding(padding)) {
            if (isWide) {
                NavigationRail {
                    AppTab.entries.forEach { tab ->
                        NavigationRailItem(
                            selected = selected == tab,
                            onClick = { selected = tab },
                            icon = { Icon(tab.icon, contentDescription = null) },
                            label = { Text(stringResource(tab.label)) }
                        )
                    }
                }
            }
            Box(Modifier.weight(1f)) {
                when {
                    result != null && showsScan -> ResultView(
                        result = result,
                        name = resultName,
                        onNameChange = { resultName = it },
                        onDone = closeResult
                    )
                    showsScan -> CardList(
                        region = region,
                        onRegionSelected = { selectedRegionType = it },
                        onCardSelected = onCardSelected,
                        onSampleSelected = onSampleSelected,
                        modifier = Modifier.fillMaxSize()
                    )
                    // 表示先の画面はまだ空。アプリバーにタブ名が出る。
                    else -> Box(Modifier.fillMaxSize())
                }
            }
        }
    }

    if (scanning) {
        AlertDialog(
            onDismissRequest = { scanner.cancel() },
            title = { Text(stringResource(R.string.scan_title)) },
            text = { Text(scanMessage) },
            confirmButton = {
                TextButton(onClick = { scanner.cancel() }) { Text(stringResource(R.string.scan_cancel)) }
            }
        )
    }
    scanError?.let { message ->
        AlertDialog(
            onDismissRequest = { scanner.clearError() },
            title = { Text(stringResource(R.string.scan_error_title)) },
            text = { Text(message) },
            confirmButton = {
                TextButton(onClick = { scanner.clearError() }) { Text(stringResource(R.string.dialog_ok)) }
            }
        )
    }
}

private tailrec fun Context.findComponentActivity(): ComponentActivity? = when (this) {
    is ComponentActivity -> this
    is ContextWrapper -> baseContext.findComponentActivity()
    else -> null
}
