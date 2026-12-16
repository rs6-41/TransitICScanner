package com.rs6apps.TransitICScanner

import android.app.Activity
import android.content.Context
import android.nfc.NfcAdapter
import android.nfc.Tag
import android.nfc.tech.NfcF
import android.os.Handler
import android.os.Looper
import android.util.Log
import java.io.IOException
import java.time.Instant
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/// 読取結果（iOS の ScanResult に対応）
data class ScanResult(
    val balance: Double,
    val idm: String,
    /// 種別の表示キー（例: "card.suica"）。判定できなければ空文字（iOS と同じ）
    val cardType: String,
    val history: List<ResultHistory>,
    val converter: ConverterType,
    val savedAt: Instant = Instant.now()
)

/// 結果画面に渡せる形に変換する
fun ScanResult.toResultSample(): ResultSample = ResultSample(
    balance = balance,
    idm = idm,
    type = cardType,
    history = history
)

/// 1回の読取セッション（iOS の NFCTagReaderSession に対応）。
/// 古いセッションのコールバックが新しいセッションを閉じないよう、参照の同一性で判定する。
private class ScanSession(
    val option: ScanOption,
    val shortName: String,
    val adapter: NfcAdapter,
    val activity: Activity,
    val context: Context
) {
    /// 制限時間の処理（閉じるときに取り消す）
    var timeout: Runnable? = null
}

/// 1枚のカードの読み取りを管理する（iOS の NFCScannerModel に対応）。
///
/// 流れは CoreNFC と同じ:
/// 1. readerSetup() でリーダーモードを開始する（案内を出し、60秒の制限時間を持つ）
/// 2. カードを検出したら接続し、対象のシステムコードに応答するかを確認する（応答しなければ待ち続ける）
/// 3. 読み取りに成功すると completeScan() で result を更新してセッションを終える
/// 4. 途中で失敗すると failSession() で scanError を更新してセッションを終える
/// 5. ユーザーのキャンセルや画面離脱は cancel() で終える（エラーは出さない）
///
/// 状態は StateFlow で公開する。カード検出は NFC のバックグラウンドスレッドで届く。
class NFCScanner {
    private val resultFlow = MutableStateFlow<ScanResult?>(null)
    val result: StateFlow<ScanResult?> = resultFlow.asStateFlow()

    private val errorFlow = MutableStateFlow<String?>(null)
    val scanError: StateFlow<String?> = errorFlow.asStateFlow()

    private val scanningFlow = MutableStateFlow(false)
    val isScanning: StateFlow<Boolean> = scanningFlow.asStateFlow()

    private val messageFlow = MutableStateFlow("")
    val alertMessage: StateFlow<String> = messageFlow.asStateFlow()

    /// 実行中のセッション（終了すると null。iOS の `session == nil` に相当）
    @Volatile private var session: ScanSession? = null

    private val mainHandler = Handler(Looper.getMainLooper())

    // MARK: - セッションの開始

    /// - shortName: 案内文に入れる短い名前（iOS の nameShort の翻訳）
    @Synchronized
    fun readerSetup(activity: Activity, option: ScanOption, shortName: String) {
        if (session != null) return
        errorFlow.value = null
        resultFlow.value = null

        val context = activity.applicationContext
        val adapter = NfcAdapter.getDefaultAdapter(activity)
        if (adapter == null) {
            errorFlow.value = context.getString(R.string.scan_error_nfc_not_supported)
            return
        }
        if (!adapter.isEnabled) {
            errorFlow.value = context.getString(R.string.scan_error_nfc_unavailable)
            return
        }

        val current = ScanSession(option, shortName, adapter, activity, context)
        session = current
        messageFlow.value = context.getString(R.string.scan_message, shortName)
        scanningFlow.value = true

        val timeout = Runnable { failSession(current, R.string.scan_error_timeout) }
        current.timeout = timeout
        mainHandler.postDelayed(timeout, SESSION_TIMEOUT_MS)

        // iOS の pollingOption に対応する。iso18092 は FeliCa（NFC-F）、iso14443 は NFC-A / NFC-B。
        var flags = 0
        if (PollingOption.iso18092 in option.pollingOption) flags = flags or NfcAdapter.FLAG_READER_NFC_F
        if (PollingOption.iso14443 in option.pollingOption) {
            flags = flags or NfcAdapter.FLAG_READER_NFC_A or NfcAdapter.FLAG_READER_NFC_B
        }
        try {
            adapter.enableReaderMode(activity, { tag -> didDetect(current, tag) }, flags, null)
        } catch (e: RuntimeException) {
            Log.w(TAG, "enableReaderMode failed", e)
            failSession(current, R.string.scan_error_read)
        }
    }

    // MARK: - 検出

    /// iOS の tagReaderSession(_:didDetect:) に対応する。NFC のバックグラウンドスレッドで呼ばれる。
    private fun didDetect(current: ScanSession, tag: Tag) {
        if (!isCurrent(current)) return
        Log.d(TAG, "scan tag detected: ${tag.techList.joinToString()}")

        val nfcF = NfcF.get(tag)
        if (nfcF == null) {
            // iOS の feliCa ガード。FeliCa 以外の定義は読取処理が未実装なので未対応として扱う
            failSession(
                current,
                if (PollingOption.iso18092 in current.option.pollingOption) R.string.scan_error_not_felica
                else R.string.scan_error_unsupported
            )
            return
        }

        try {
            nfcF.connect()
            Log.d(TAG, "scan tag connected")
            if (!isCurrent(current)) return
            updateMessage(current, current.context.getString(R.string.scan_scanning))

            // iOS の NFCTagReaderSession.Configuration(feliCaSystemCodes:) に相当する絞り込み。
            // 対象のシステムコードに応答しないカードは iOS では検出されないため、エラーにせず待ち続ける。
            val systemCodes = current.option.felicaSystemCodes.orEmpty()
            if (systemCodes.isNotEmpty() && systemCodes.none { pollFeliCaSystem(nfcF, hexToBytes(it)) }) {
                Log.d(TAG, "tag does not answer the configured system codes; keep waiting")
                updateMessage(current, current.context.getString(R.string.scan_message, current.shortName))
                return
            }

            val result = readFeliCa(current.option, NfcFFeliCaTag(nfcF, tag.id))
            if (result == null) {
                failSession(current, R.string.scan_error_read)
            } else {
                completeScan(current, result)
            }
        } catch (e: ScanReadException) {
            failSession(current, e.messageRes, *e.formatArgs)
        } catch (e: IOException) {
            // iOS の connect エラーは localizedDescription をそのまま表示する
            failSession(current, R.string.scan_error_read)
        } catch (e: RuntimeException) {
            // NFC 層の想定外の例外で端末のリーダーモードを残さないよう、必ず終了させる
            Log.w(TAG, "unexpected NFC error", e)
            failSession(current, R.string.scan_error_read)
        } finally {
            runCatching { nfcF.close() }
        }
    }

    /// カード定義ごとの読取処理へ振り分ける（iOS の switchCard / readFeliCa に相当）。
    /// テスト用に交通系IC（Suica）のみ実装する。
    private fun readFeliCa(option: ScanOption, tag: FeliCaTagReading): ScanResult? = when (option.id) {
        CardID.jpIC -> jpICRead(tag, option.historyCount)
        else -> throw ScanReadException(R.string.scan_error_unsupported)
    }

    // MARK: - 終了

    /// 読み取り成功（iOS の completeScan に相当）
    @Synchronized
    private fun completeScan(current: ScanSession, result: ScanResult) {
        if (!isCurrent(current)) return
        resultFlow.value = result
        updateMessage(current, current.context.getString(R.string.scan_done))
        closeSession()
    }

    /// 読み取り失敗（iOS の session.invalidate(errorMessage:) に相当）
    @Synchronized
    private fun failSession(current: ScanSession, messageRes: Int, vararg args: Any) {
        if (!isCurrent(current)) return
        errorFlow.value = current.context.getString(messageRes, *args)
        closeSession()
    }

    /// ユーザーのキャンセル・画面離脱（iOS の userCanceled に相当）。エラーは出さない。
    @Synchronized
    fun cancel() {
        if (session == null) return
        closeSession()
    }

    fun clearError() {
        errorFlow.value = null
    }

    fun clearResult() {
        resultFlow.value = null
    }

    private fun isCurrent(current: ScanSession): Boolean = session === current

    private fun updateMessage(current: ScanSession, message: String) {
        if (isCurrent(current)) messageFlow.value = message
    }

    private fun closeSession() {
        val closing = session ?: return
        session = null
        closing.timeout?.let { mainHandler.removeCallbacks(it) }
        scanningFlow.value = false
        runCatching { closing.adapter.disableReaderMode(closing.activity) }
    }

    private companion object {
        const val TAG = "NFCScanner"

        /// CoreNFC の既定のセッション時間（約60秒）に合わせた読取の制限時間
        const val SESSION_TIMEOUT_MS = 60_000L
    }
}
