package com.rs6apps.TransitICScanner

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*

@Composable
fun CardDetailView(
    card: CardInfo,
    isFavorite: Boolean,
    onFavoriteChange: (Boolean) -> Unit,
    onBack: () -> Unit,
    modifier: Modifier = Modifier
) {
    BackHandler(onBack = onBack)

    Column(modifier = modifier) {
        TextButton(onClick = onBack) { Text("戻る") }
        ListItem(headlineContent = { Text(card.displayName(), style = MaterialTheme.typography.headlineMedium) })
        ListItem(
            headlineContent = { Text("お気に入り") },
            trailingContent = { Switch(checked = isFavorite, onCheckedChange = onFavoriteChange) }
        )
    }
}
