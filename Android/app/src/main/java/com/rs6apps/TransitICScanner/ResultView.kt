package com.rs6apps.TransitICScanner

import android.content.res.Configuration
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
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.*
import com.rs6apps.TransitICScanner.ui.theme.TransitICScannerTheme
import java.time.format.DateTimeFormatter
import java.util.Locale
import androidx.compose.ui.text.font.FontWeight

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

// 結果画面の表示名の既定値（カードの種類名）。アプリバーのタイトルと入力欄の初期値に使う。
internal fun ResultSample.displayType(): String = if (type == "card.suica") "Suica" else type

// 戻る操作は BackHandler で扱う。アプリバー（タイトル・戻る・完了）は AppTabs が持つ。
@Composable
fun ResultView(result: ResultSample, name: String, onNameChange: (String) -> Unit, onDone: () -> Unit) {
    BackHandler(onBack = onDone)
    ResultScreen(result = result, name = name, onNameChange = onNameChange)
}

// BackHandler・アプリバーを含まない画面本体。プレビューはこちらを使う（BackHandler は Preview 環境に
// OnBackPressedDispatcherOwner が無く例外になるため）。
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun ResultScreen(result: ResultSample, name: String, onNameChange: (String) -> Unit) {
    val type = result.displayType()
    var design by rememberSaveable(result.idm) { mutableIntStateOf(0) }
    var expanded by remember { mutableStateOf(false) }
    val rows = remember(result) { result.historyRows() }
    // 外側（AppTabs）の Scaffold がアプリバー分の余白を持つため、ここでは余白を足さない
    Scaffold(contentWindowInsets = WindowInsets(0, 0, 0, 0)) { padding ->
        LazyColumn(
            modifier = Modifier.padding(padding).imePadding(),
            contentPadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            item {
                OutlinedTextField(
                    value = name,
                    onValueChange = onNameChange,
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
                                Text(designs[design].first,style = MaterialTheme.typography.bodyLarge)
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
        Text(stringResource(label), Modifier.weight(1f), color = MaterialTheme.colorScheme.onSurfaceVariant, fontWeight = FontWeight.Bold)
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

@Preview(name = "Result", showBackground = true)
@Composable
private fun ResultScreenPreview() {
    TransitICScannerTheme {
        ResultScreen(result = requireNotNull(jpIC.sample), name = "Suica", onNameChange = {})
    }
}

@Preview(name = "Result (dark)", showBackground = true, uiMode = Configuration.UI_MODE_NIGHT_YES)
@Composable
private fun ResultScreenDarkPreview() {
    TransitICScannerTheme(darkTheme = true) {
        ResultScreen(result = requireNotNull(jpIC.sample), name = "Suica", onNameChange = {})
    }
}

@Preview(name = "History rows", showBackground = true)
@Composable
private fun HistoryRowsPreview() {
    TransitICScannerTheme {
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            requireNotNull(jpIC.sample).historyRows().forEach { (row, change) ->
                HistoryRow(row, change)
            }
        }
    }
}
