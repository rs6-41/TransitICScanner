package com.rs6apps.TransitICScanner

import java.time.LocalDate
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test

/// 実機なしで検証する。FeliCa の応答をテスト用に組み立てて、iOS の jpIC 読取と同じ結果になるかを確認する。
class JpICScanTest {

    /// 通信の代わりに、サービスコードとブロック番号に応じた応答を返すテスト用のタグ
    private class FakeFeliCaTag(
        override val currentIDm: ByteArray,
        private val respond: (serviceCode: ByteArray, blockNumbers: List<Int>) -> FeliCaReadResponse
    ) : FeliCaTagReading {
        override fun readWithoutEncryption(
            serviceCodeList: List<ByteArray>,
            blockList: List<ByteArray>
        ): FeliCaReadResponse {
            val blockNumbers = blockList.map { it[1].unsigned() }
            return respond(serviceCodeList.single(), blockNumbers)
        }
    }

    /// 16 byte の履歴ブロックを作る（iOS の解析と同じバイト配置）
    private fun historyBlock(
        processType: Int,
        year: Int,
        month: Int,
        day: Int,
        balance: Int,
        transactionId: Int
    ): ByteArray {
        val rawDate = ((year - 2000) shl 9) or (month shl 5) or day
        val block = ByteArray(16)
        block[1] = processType.toByte()
        block[4] = (rawDate shr 8).toByte()
        block[5] = (rawDate and 0xFF).toByte()
        block[6] = 0x03
        block[7] = 0x0D
        block[10] = (balance and 0xFF).toByte()
        block[11] = (balance shr 8).toByte()
        block[13] = (transactionId shr 8).toByte()
        block[14] = (transactionId and 0xFF).toByte()
        return block
    }

    private fun balanceBlock(balance: Int): ByteArray {
        val block = ByteArray(16)
        block[11] = (balance and 0xFF).toByte()
        block[12] = (balance shr 8).toByte()
        return block
    }

    private val idm = byteArrayOf(0x01, 0x12, 0x03, 0x12, 0x34, 0x56, 0x78, 0x90.toByte())

    private fun okResponse(vararg blocks: ByteArray) =
        FeliCaReadResponse(0, 0, blocks.toList())

    @Test
    fun balanceReadsLittleEndianBytes11And12() {
        val tag = FakeFeliCaTag(idm) { service, blocks ->
            assertEquals(listOf(0x8B.toByte(), 0x00.toByte()).toList(), service.toList())
            assertEquals(listOf(0), blocks)
            okResponse(balanceBlock(1099))
        }
        assertEquals(1099, jpICBalance(tag))
    }

    @Test
    fun balanceFailsWithStatusMessageWhenStatusFlagIsNotZero() {
        val tag = FakeFeliCaTag(idm) { _, _ -> FeliCaReadResponse(0xFF, 0xA1, emptyList()) }
        try {
            jpICBalance(tag)
            fail("ScanReadException expected")
        } catch (e: ScanReadException) {
            assertEquals(R.string.scan_error_status, e.messageRes)
            assertEquals(listOf<Any>(0xFF, 0xA1), e.formatArgs.toList())
        }
    }

    @Test
    fun historyParsesDateBalanceAndTransactionIdAndSkipsEmptyBlocks() {
        val tag = FakeFeliCaTag(idm) { service, blocks ->
            assertEquals(listOf(0x0F.toByte(), 0x09.toByte()).toList(), service.toList())
            // 1 件目は有効、2 件目は全て 0（除外）、3 件目は有効
            val blocksData = blocks.map { number ->
                when (number) {
                    0 -> historyBlock(0x16, 2026, 1, 3, 1099, 152)
                    1 -> ByteArray(16)
                    else -> historyBlock(0x02, 2025, 12, 29, 1500, 151)
                }
            }
            okResponse(*blocksData.toTypedArray())
        }

        val history = requireNotNull(jpICHistory(tag, 3))

        assertEquals(2, history.size)
        assertEquals(LocalDate.of(2026, 1, 3).atStartOfDay(), history[0].date)
        assertEquals(1099.0, history[0].balance, 0.0)
        assertEquals(0x16.toUByte(), history[0].processType)
        assertEquals(152, history[0].transactionId)
        assertEquals(LocalDate.of(2025, 12, 29).atStartOfDay(), history[1].date)
        assertEquals(1500.0, history[1].balance, 0.0)
    }

    @Test
    fun historyReadsInChunksOfTenBlocks() {
        val requested = mutableListOf<List<Int>>()
        val tag = FakeFeliCaTag(idm) { _, blocks ->
            requested += blocks
            okResponse(*Array(blocks.size) { ByteArray(16) })
        }
        jpICHistory(tag, 20)
        assertEquals(listOf((0 until 10).toList(), (10 until 20).toList()), requested)
    }

    @Test
    fun historyReturnsNullWhenAChunkFails() {
        val tag = FakeFeliCaTag(idm) { _, _ -> FeliCaReadResponse(0xFF, 0x00, emptyList()) }
        assertNull(jpICHistory(tag, 20))
    }

    @Test
    fun cardTypeMatchesSuicaByMakerAndCardCode() {
        assertEquals("card.suica", jpICCheckCardType("0112031212345678", jpICCheckIDs))
        assertEquals("card.suica", jpICCheckCardType("0114011412345678", jpICCheckIDs))
        assertEquals("", jpICCheckCardType("0999000012345678", jpICCheckIDs))
    }

    @Test
    fun readReturnsScanResultWithSuicaHistoryAndBalance() {
        val tag = FakeFeliCaTag(idm) { service, blocks ->
            if (service[0] == 0x8B.toByte()) {
                okResponse(balanceBlock(1099))
            } else {
                okResponse(*Array(blocks.size) { historyBlock(0x16, 2026, 1, 3, 1099, 152) })
            }
        }
        val result = requireNotNull(jpICRead(tag, 20))

        assertEquals(1099.0, result.balance, 0.0)
        assertEquals("0112031234567890", result.idm)
        assertEquals("card.suica", result.cardType)
        assertEquals(ConverterType.jpIC, result.converter)
        assertTrue(result.history.isNotEmpty())
    }

    @Test
    fun readCommandBytesMatchFeliCaReadWithoutEncryptionLayout() {
        val command = buildReadWithoutEncryptionCommand(
            idm,
            listOf(byteArrayOf(0x8B.toByte(), 0x00)),
            listOf(byteArrayOf(0x80.toByte(), 0x00))
        )
        val expected = byteArrayOf(0x06) + idm + byteArrayOf(0x01, 0x8B.toByte(), 0x00, 0x01, 0x80.toByte(), 0x00)
        assertEquals(expected.toList(), command.toList())
    }

    @Test
    fun responseParserAcceptsFramesWithAndWithoutLengthByte() {
        // 応答本体: 0x07, IDm 8, SF1, SF2, ブロック数 1, ブロック 16
        val body = byteArrayOf(0x07) + idm + byteArrayOf(0x00, 0x00, 0x01) + ByteArray(16) { 0x11 }
        val withLength = byteArrayOf((body.size + 1).toByte()) + body

        assertEquals(1, parseReadWithoutEncryptionResponse(body).blocks.size)
        assertEquals(1, parseReadWithoutEncryptionResponse(withLength).blocks.size)
    }

    @Test
    fun responseParserReturnsStatusWithoutBlocksOnError() {
        val body = byteArrayOf(0x07) + idm + byteArrayOf(0x01, 0x70, 0x00)
        val response = parseReadWithoutEncryptionResponse(body)
        assertEquals(0x01, response.status1)
        assertEquals(0x70, response.status2)
        assertTrue(response.blocks.isEmpty())
    }
}
