package com.rs6apps.TransitICScanner

import android.content.res.Configuration
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.*
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.material.icons.*
import androidx.compose.material.icons.automirrored.rounded.*
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.text.style.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.*
import androidx.compose.ui.*
import androidx.compose.ui.res.*
import androidx.compose.ui.unit.*
import androidx.compose.ui.tooling.preview.*
import com.rs6apps.TransitICScanner.ui.theme.TransitICScannerTheme

@Composable
fun CardInfo.displayName(): String = when (name) {
    "cardList.jpIC" -> stringResource(R.string.card_list_jp_ic)
    "cardList.cnTunion" -> stringResource(R.string.card_list_cn_tunion)
    "cardList.hkOctopus" -> stringResource(R.string.card_list_hk_octopus)
    "cardList.twICash" -> stringResource(R.string.card_list_tw_icash)
    "cardList.krOneCard" -> stringResource(R.string.card_list_kr_one_card)
    "cardList.jpIC_icsca" -> stringResource(R.string.card_list_jp_ic_icsca)
    "cardList.jpDoCard" -> stringResource(R.string.card_list_jp_do_card)
    "cardList.jpOKICA" -> stringResource(R.string.card_list_jp_okica)
    "cardList.jpIC_SAPICA" -> stringResource(R.string.card_list_jp_ic_sapica)
    "cardList.jpIC_IruCa" -> stringResource(R.string.card_list_jp_ic_iru_ca)
    "cardList.jpRapica" -> stringResource(R.string.card_list_jp_rapica)
    "cardList.jpNplus" -> stringResource(R.string.card_list_jp_nplus)
    "cardList.usClipper" -> stringResource(R.string.card_list_us_clipper)
    "cardList.idKAI" -> stringResource(R.string.card_list_id_kai)
    "cardList.spEZLink" -> stringResource(R.string.card_list_sp_ezlink)
    else -> name
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            TransitICScannerTheme {
                AppTabs()
            }
        }
    }
}

// スキャンタブの中身。アプリバーは AppTabs が持つ。region が null なら地域一覧、あれば地域のカード一覧。
@Composable
fun CardList(
    region: RegionList?,
    onRegionSelected: (RegionType) -> Unit,
    onCardSelected: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val regionState = rememberLazyListState()
    val listState = key(region) { rememberLazyListState() }

    when (region) {
        null -> LazyColumn(modifier = modifier, state = regionState) {
            // item(key = "currentLocationSection") { }
            item { SectionTitle(R.string.other_regions) }
            items(regionLists.filter { !cardsByRegion[it.first].isNullOrEmpty() }, key = { it.first }) { entry ->
                ListItem(
                    headlineContent = { Text(stringResource(entry.first.title)) },
                    leadingContent = { RegionIcon() },
                    trailingContent = { Icon(Icons.AutoMirrored.Rounded.KeyboardArrowRight, null) },
                    modifier = Modifier.clickable { onRegionSelected(entry.first) }
                )
            }
            item { CardNotice() }
        }
        else -> RegionCardsContent(
            region = region,
            onCardClick = onCardSelected,
            modifier = modifier,
            state = listState
        )
    }
}

// 地域別のカード一覧の本体（Scaffold・BackHandler を含まない）。プレビューもこちらを使う。
@Composable
internal fun RegionCardsContent(
    region: RegionList,
    onCardClick: (String) -> Unit,
    modifier: Modifier = Modifier,
    state: LazyListState = rememberLazyListState()
) {
    LazyColumn(modifier = modifier, state = state) {
        for (section in listOfNotNull(region.first, region.second)) {
            val cards = cardsByRegion[section].orEmpty()
            if (cards.isEmpty()) continue
            if (section == region.second) item { SectionTitle(section.title) }
            items(cards, key = { it.scanOption.name }) { item ->
                val id = item.scanOption.name
                ListItem(
                    headlineContent = { Text(item.displayName()) },
                    leadingContent = {
                        Icon(Icons.Rounded.CreditCard, null, tint = MaterialTheme.colorScheme.primary)
                    },
                    modifier = Modifier.clickable { onCardClick(id) }
                )
            }
        }
        item { CardNotice() }
    }
}

@Composable
private fun RegionIcon() {
    Surface(
        modifier = Modifier.size(40.dp),
        shape = MaterialTheme.shapes.medium,
        color = Color(0xFF1565C0),
        contentColor = Color.White
    ) {
        Icon(Icons.Rounded.Public, contentDescription = null, modifier = Modifier.padding(8.dp))
    }
}

@Composable
private fun SectionTitle(title: Int) {
    Text(
        stringResource(title),
        modifier = Modifier.padding(16.dp),
        style = MaterialTheme.typography.titleSmall,
        color = MaterialTheme.colorScheme.primary
    )
}

@Composable
private fun CardNotice() {
    Text(
        stringResource(R.string.card_list_notice),
        modifier = Modifier.padding(16.dp),
        style = MaterialTheme.typography.bodySmall,
        color = MaterialTheme.colorScheme.onSurfaceVariant
    )
}

@Preview(name = "Card list", showBackground = true)
@Composable
fun CardListPreview() {
    TransitICScannerTheme {
        CardList(region = null, onRegionSelected = {}, onCardSelected = {})
    }
}

@Preview(name = "List parts", showBackground = true)
@Composable
private fun CardListPartsPreview() {
    TransitICScannerTheme {
        Column {
            SectionTitle(R.string.other_regions)
            ListItem(
                headlineContent = { Text(stringResource(RegionType.eastAsia.title)) },
                leadingContent = { RegionIcon() },
                trailingContent = { Icon(Icons.AutoMirrored.Rounded.KeyboardArrowRight, null) }
            )
            CardNotice()
        }
    }
}

@Preview(name = "Region cards: East Asia + Japan local", showBackground = true)
@Composable
private fun RegionCardsPreview() {
    TransitICScannerTheme {
        RegionCardsContent(
            region = regionLists.first { it.first == RegionType.eastAsia },
            onCardClick = {}
        )
    }
}

@Preview(name = "Region cards: South East Asia (dark)", showBackground = true, uiMode = Configuration.UI_MODE_NIGHT_YES)
@Composable
private fun RegionCardsDarkPreview() {
    TransitICScannerTheme(darkTheme = true) {
        RegionCardsContent(
            region = regionLists.first { it.first == RegionType.southEastAsia },
            onCardClick = {}
        )
    }
}
