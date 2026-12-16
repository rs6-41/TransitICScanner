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
import androidx.compose.ui.tooling.preview.*
import com.rs6apps.TransitICScanner.ui.theme.TransitICScannerTheme

@Composable
fun CardInfo.displayName(): String = when (name) {
    "cardList.jpIC" -> androidx.compose.ui.res.stringResource(R.string.card_list_jp_ic)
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
