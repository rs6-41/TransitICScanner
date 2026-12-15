package com.rs6apps.TransitICScanner

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.selection.*
import androidx.compose.material.icons.*
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.res.*
import androidx.compose.ui.semantics.*

@Composable
fun CardDetailView(
    isFavorite: Boolean,
    onFavoriteChange: (Boolean) -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(modifier = modifier) {
        Column {
            ListItem(
                headlineContent = { Text(stringResource(R.string.favorite)) },
                leadingContent = { Icon(if (isFavorite) Icons.Rounded.Star else Icons.Rounded.StarBorder, null) },
                trailingContent = { Switch(checked = isFavorite, onCheckedChange = null) },
                modifier = Modifier.toggleable(isFavorite, role = Role.Switch, onValueChange = onFavoriteChange)
            )
        }
    }
}
