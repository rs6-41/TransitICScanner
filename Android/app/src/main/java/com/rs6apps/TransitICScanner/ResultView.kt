package com.rs6apps.TransitICScanner

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.text.selection.*
import androidx.compose.material.icons.*
import androidx.compose.material.icons.automirrored.rounded.*
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.res.*
import androidx.compose.ui.text.style.*
import androidx.compose.ui.unit.*
import java.time.format.DateTimeFormatter
import java.util.Locale

private val designs = listOf(
    "Suica" to R.drawable.jpic_suica,
    "PASMO" to R.drawable.jpic_pasmo,
    "ICOCA" to R.drawable.jpic_icoca,
    "TOICA" to R.drawable.jpic_toica,
    "nimoca" to R.drawable.jpic_nimoca,
    "manaca" to R.drawable.jpic_manaca,
    "はやかけん" to R.drawable.jpic_hayakaken,
    "SUGOCA" to R.drawable.jpic_sugoca,
    "SAPICA" to R.drawable.jpic_sapica,
    "IruCa" to R.drawable.jpic_iruca,
    "icsca" to R.drawable.jpic_icsca
)

private val dateFormat = DateTimeFormatter.ofPattern("yyyy/M/d")
private fun yen(value: Double) = String.format(Locale.JAPAN, "%,.0f円", value)

internal fun ResultSample.historyRows(): List<Pair<ResultHistory, Double?>> {
    val sorted = history.sortedByDescending { it.transactionId }
    return sorted.mapIndexed { index, row ->
        val previous = sorted.getOrNull(index + 1)
        val change = when {
            previous != null -> row.balance - previous.balance
            row.processType?.toInt() == 0x19 -> row.balance
            else -> row.amount
        }
        row to change
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ResultView(result: ResultSample, onDone: () -> Unit) {
    val type = if (result.type == "card.suica") "Suica" else result.type
    var name by rememberSaveable(result.idm) { mutableStateOf(type) }
    var design by rememberSaveable(result.idm) { mutableIntStateOf(0) }
    var expanded by remember { mutableStateOf(false) }
    val rows = remember(result) { result.historyRows() }
    BackHandler(onBack = onDone)
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(name.ifBlank { type }, maxLines = 1, overflow = TextOverflow.Ellipsis) },
                navigationIcon = {
                    IconButton(onClick = onDone) {
                        Icon(Icons.AutoMirrored.Rounded.ArrowBack, stringResource(R.string.back))
                    }
                },
                actions = {
                    IconButton(onClick = onDone) {
                        Icon(Icons.Rounded.Check, stringResource(R.string.result_done))
                    }
                }
            )
        }
    ) { padding ->
        LazyColumn(
            modifier = Modifier.padding(padding).imePadding(),
            contentPadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            item {
                OutlinedTextField(
                    value = name,
                    onValueChange = { name = it },
                    label = { Text(stringResource(R.string.result_name)) },
                    placeholder = { Text(type) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
            }
            item {
                Box {
                    ListItem(
                        headlineContent = { Text(stringResource(R.string.result_icon)) },
                        leadingContent = { DesignImage(design) },
                        trailingContent = {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(designs[design].first)
                                Icon(Icons.Rounded.ArrowDropDown, null)
                            }
                        },
                        modifier = Modifier.clickable { expanded = true }
                    )
                    DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                        designs.forEachIndexed { index, entry ->
                            DropdownMenuItem(
                                text = { Text(entry.first) },
                                leadingIcon = { DesignImage(index) },
                                onClick = { design = index; expanded = false }
                            )
                        }
                    }
                }
            }
            item {
                Text(stringResource(R.string.result_info), style = MaterialTheme.typography.titleMedium)
            }
            item {
                SelectionContainer {
                    Column {
                        Surface(shape = MaterialTheme.shapes.large, color = MaterialTheme.colorScheme.primaryContainer) {
                            Row(Modifier.fillMaxWidth().padding(20.dp), verticalAlignment = Alignment.CenterVertically) {
                                Text(stringResource(R.string.result_balance), Modifier.weight(1f))
                                Text(yen(result.balance), style = MaterialTheme.typography.headlineMedium)
                            }
                        }
                        InfoLine(R.string.result_category, stringResource(R.string.result_jpic))
                        InfoLine(R.string.result_type, type)
                        InfoLine(R.string.result_id, result.idm)
                    }
                }
            }
            item {
                Text(stringResource(R.string.result_limit, jpIC.scanOption.historyCount),
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            item {
                Text(stringResource(R.string.result_history, rows.size), style = MaterialTheme.typography.titleMedium)
            }
            items(rows, key = { it.first.transactionId }) { (row, change) ->
                HistoryRow(row, change)
            }
        }
    }
}

@Composable
private fun DesignImage(index: Int) {
    Image(painterResource(designs[index].second), null, Modifier.size(44.dp, 30.dp))
}

@Composable
private fun InfoLine(label: Int, value: String) {
    Row(Modifier.fillMaxWidth().padding(horizontal = 4.dp, vertical = 12.dp)) {
        Text(stringResource(label), Modifier.weight(1f), color = MaterialTheme.colorScheme.onSurfaceVariant)
        Text(value)
    }
}

@Composable
private fun HistoryRow(row: ResultHistory, change: Double?) {
    val label = when (row.processType?.toInt()) {
        0x19 -> R.string.result_new
        0x02 -> R.string.result_charge
        0x16 -> R.string.result_ride
        else -> R.string.result_other
    }
    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text(stringResource(label), style = MaterialTheme.typography.titleSmall)
            Text(row.date.format(dateFormat), color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text(yen(row.balance))
            if (change != null) {
                val positive = if (isSystemInDarkTheme()) Color(0xFF81C784) else Color(0xFF216E39)
                Text(
                    if (change >= 0) "+" + yen(change) else yen(change),
                    color = if (change >= 0) positive else MaterialTheme.colorScheme.error
                )
            }
        }
        HorizontalDivider()
    }
}
