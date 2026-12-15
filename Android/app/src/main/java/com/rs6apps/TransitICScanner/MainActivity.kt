package com.rs6apps.TransitICScanner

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
                CardList()
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CardList(modifier: Modifier = Modifier) {
    var selectedCardId by rememberSaveable { mutableStateOf<String?>(null) }
    var favorites by rememberSaveable { mutableStateOf(listOf<String>()) }
    var selectedRegion by rememberSaveable { mutableStateOf<RegionType?>(null) }
    val regionState = rememberLazyListState()
    val listState = key(selectedRegion) { rememberLazyListState() }

    val card = relCards.find { it.scanOption.name == selectedCardId }
    val region = regionLists.find { it.first == selectedRegion }
    val goBack: () -> Unit = {
        if (card != null) selectedCardId = null else selectedRegion = null
    }
    BackHandler(enabled = card != null || region != null, onBack = goBack)

    Scaffold(
        modifier = modifier,
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        card?.displayName() ?: stringResource(region?.first?.title ?: R.string.card_list_title),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                },
                navigationIcon = {
                    if (region != null || card != null) {
                        IconButton(onClick = goBack) {
                            Icon(Icons.AutoMirrored.Rounded.ArrowBack, stringResource(R.string.back))
                        }
                    }
                }
            )
        }
    ) { padding ->
        val content = Modifier.fillMaxSize().padding(padding)
        when {
            card != null -> {
                val id = card.scanOption.name
                CardDetailView(
                    isFavorite = id in favorites,
                    onFavoriteChange = { favorites = if (it) favorites + id else favorites - id },
                    modifier = content
                )
            }
            region == null -> LazyColumn(modifier = content, state = regionState) {
                // item(key = "currentLocationSection") { }
                item { SectionTitle(R.string.other_regions) }
                items(regionLists.filter { !cardsByRegion[it.first].isNullOrEmpty() }, key = { it.first }) { entry ->
                    ListItem(
                        headlineContent = { Text(stringResource(entry.first.title)) },
                        leadingContent = { RegionIcon() },
                        trailingContent = { Icon(Icons.AutoMirrored.Rounded.KeyboardArrowRight, null) },
                        modifier = Modifier.clickable { selectedRegion = entry.first }
                    )
                }
                item { CardNotice() }
            }
            else -> LazyColumn(modifier = content, state = listState) {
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
                            trailingContent = {
                                if (id in favorites) {
                                    Icon(Icons.Rounded.Star, stringResource(R.string.favorite),
                                        tint = MaterialTheme.colorScheme.primary)
                                }
                            },
                            modifier = Modifier.clickable { selectedCardId = id }
                        )
                    }
                }
                item { CardNotice() }
            }
        }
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

@Preview(showBackground = true)
@Composable
fun CardListPreview() {
    TransitICScannerTheme {
        CardList()
    }
}
