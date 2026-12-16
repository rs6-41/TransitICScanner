package com.rs6apps.TransitICScanner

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
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationRail
import androidx.compose.material3.NavigationRailItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextOverflow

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
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AppTabs(modifier: Modifier = Modifier) {
    var selected by rememberSaveable { mutableStateOf(AppTab.Scan) }
    var selectedRegionType by rememberSaveable { mutableStateOf<RegionType?>(null) }
    var selectedCardId by rememberSaveable { mutableStateOf<String?>(null) }
    val isWide = LocalConfiguration.current.screenWidthDp >= wideScreenMinWidthDp

    val region = regionLists.find { it.first == selectedRegionType }
    val card = relCards.find { it.scanOption.name == selectedCardId }
    val sample = card?.let { it.sample ?: ResultSample(0.0, "0000000000000000", it.displayName(), emptyList()) }
    // 結果画面の表示名。カードを開き直すたびに種類名から始まる。
    var resultName by rememberSaveable(selectedCardId) { mutableStateOf(sample?.displayType().orEmpty()) }
    val showsScan = selected == AppTab.Scan
    val showsResult = sample != null && showsScan

    val goBackToRegions: () -> Unit = { selectedRegionType = null }
    val closeResult: () -> Unit = { selectedCardId = null }
    BackHandler(enabled = showsScan && !showsResult && region != null, onBack = goBackToRegions)

    val titleRes = if (showsScan) region?.first?.title ?: R.string.card_list_title else selected.label

    Scaffold(
        modifier = modifier,
        topBar = {
            if (sample != null && showsScan) {
                TopAppBar(
                    title = {
                        Text(
                            resultName.ifBlank { sample.displayType() },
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
                    sample != null && showsScan -> ResultView(
                        result = sample,
                        name = resultName,
                        onNameChange = { resultName = it },
                        onDone = closeResult
                    )
                    showsScan -> CardList(
                        region = region,
                        onRegionSelected = { selectedRegionType = it },
                        onCardSelected = { selectedCardId = it },
                        modifier = Modifier.fillMaxSize()
                    )
                    // 表示先の画面はまだ空。アプリバーにタブ名が出る。
                    else -> Box(Modifier.fillMaxSize())
                }
            }
        }
    }
}
