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
import androidx.compose.ui.tooling.preview.Preview
import com.rs6apps.TransitICScanner.ui.theme.TransitICScannerTheme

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

@Preview(name = "Detail (not favorite)", showBackground = true)
@Composable
private fun CardDetailViewPreview() {
    TransitICScannerTheme {
        CardDetailView(isFavorite = false, onFavoriteChange = {})
    }
}

@Preview(name = "Detail (favorite)", showBackground = true)
@Composable
private fun CardDetailViewFavoritePreview() {
    TransitICScannerTheme {
        CardDetailView(isFavorite = true, onFavoriteChange = {})
    }
}
