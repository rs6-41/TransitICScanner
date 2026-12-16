package com.rs6apps.TransitICScanner

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.*
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.*
import androidx.compose.ui.*
import androidx.compose.ui.res.*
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
                Scaffold( modifier = Modifier.fillMaxSize() ) { innerPadding ->
                    CardList(modifier = Modifier.padding(innerPadding))
                }
            }
        }
    }
}

@Composable
fun CardList(modifier: Modifier = Modifier) {
    var selectedCardId by rememberSaveable { mutableStateOf<String?>(null) }
    var favorites by rememberSaveable { mutableStateOf(listOf<String>()) }
    val listState = rememberLazyListState()

    val cardId = selectedCardId
    val card = relCards.find { it.scanOption.name == cardId }
    if (cardId != null && card != null) {
        CardDetailView(
            card = card,
            isFavorite = cardId in favorites,
            onFavoriteChange = { favorites = if (it) favorites + cardId else favorites - cardId },
            onBack = { selectedCardId = null },
            modifier = modifier
        )
        return
    }

    LazyColumn(modifier = modifier.fillMaxSize(), state = listState) {
        items(relCards, key = { it.scanOption.name }) { item ->
            val id = item.scanOption.name
            ListItem(
                headlineContent = { Text(item.displayName()) },
                trailingContent = { if (id in favorites) Text("★") },
                modifier = Modifier.clickable { selectedCardId = id }
            )
            HorizontalDivider()
        }
    }
}

@Preview(showBackground = true)
@Composable
fun CardListPreview() {
    TransitICScannerTheme {
        CardList()
    }
}
