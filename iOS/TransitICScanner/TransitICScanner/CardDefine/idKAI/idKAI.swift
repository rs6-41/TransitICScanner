import SwiftUI
import Foundation
import CoreNFC

let idKAI = CardInfo(
    logo: "idKAI",
    name: "cardList.idKAI",
    sortName: "cardList.idKAI.sortName",
    area: .id,
    countryCode: ["id"],
    prefectures: ["Jakarta"],
    regionOption: .southEastAsia,
    description: "cardList.idKAI.description",
    scannedDescription: "idKAI.scand.description",
    searchWords: ["KAI", "Commuter", "Kartu Multi Trip", "KMT", "Jakarta", "Indonesia"],
    scanOption: ScanOption(
        id: .idKAI,
        nameShort: "idKAI.short",
        scanType: .nfc,
        pollingOption: [.iso18092],
        felicaSystemCodes: ["90B7"],
        historyCount: 20,
        currencyType: .idr,
        converter: .idKAI,
        scrapingView: nil
    ),
    information: nil,
    sample: ResultSample(
        balance: 4000,
        idm: "0127FFFFFFFF6EAB",
        type: "card.idKAI",
        history: []
    )
)

extension NFCScannerModel {

    /// KAI Commuter (KMT) を読み取る。内蔵リーダー・外部リーダー共通。
    func idKAIRead(_ felicaTag: any FeliCaTagReading) async -> ScanResult? {
        guard
            let data = await idKAIReadData(
                felicaTag,
                count: self.scanOption.historyCount
            )
        else {
            return nil
        }

        let info = idKAIInfo(felicaTag, data: data)

        return ScanResult(
            balance: Double(data.balance),
            isHistory: true,
            history: data.histories,
            info: info,
            converter: idKAI.scanOption.converter,
            isLastHide: true,
            description: idKAI.scannedDescription,
            savedAt: Date.now
        )
    }

    func idKAIReadData(
        _ felicaTag: any FeliCaTagReading,
        count: Int
    ) async -> KAIData? {
        guard
            let idBlock = await idKAIReadBlocks(
                felicaTag,
                service: Data(IdKAIProtocol.identityService),
                blocks: [UInt8(IdKAIProtocol.identityStart)]
            )?.first
        else {
            Log.debug("KAI: ID ブロック(0x300B)を読めませんでした")
            return nil
        }

        guard
            let balanceBlock = await idKAIReadBlocks(
                felicaTag,
                service: Data(IdKAIProtocol.balanceService),
                blocks: [UInt8(IdKAIProtocol.balanceStart)]
            )?.first
        else {
            Log.debug("KAI: 残高ブロック(0x1017)を読めませんでした")
            return nil
        }

        let historyBlocks = await idKAIReadHistoryBlocks(
            felicaTag,
            service: Data(IdKAIProtocol.historyService),
            maxCount: min(max(count, 0), IdKAIProtocol.historyCount)
        )

        guard
            let data = KAIData.parse(
                idBlock: idBlock,
                balanceBlock: balanceBlock,
                historyBlocks: historyBlocks
            )
        else {
            // セッションの終了は呼び出し元に任せる（外部リーダーでも共有する）。
            return nil
        }

        return data
    }

    /// 履歴ブロックを先頭から1ブロックずつ読む。
    ///
    /// カードに保存されている履歴の件数より後ろのブロックは読めない（ステータスエラーになる）ため、
    /// まとめて読むと履歴が少ないカードで読取全体が失敗する。
    /// 読めないブロック・空のブロックに達したら、そこまでを履歴として返す。
    func idKAIReadHistoryBlocks(
        _ tag: any FeliCaTagReading,
        service: Data,
        maxCount: Int
    ) async -> [Data] {
        var blocks: [Data] = []

        for index in 0..<min(max(maxCount, 0), IdKAIProtocol.historyCount) {
            let number = UInt8(IdKAIProtocol.historyStart + index)
            guard let block = await idKAIReadBlocks(tag, service: service, blocks: [number])?.first else {
                Log.debug("KAI: 履歴ブロック \(index) 以降は読めないため終了")
                break
            }

            if block.allSatisfy({ $0 == 0 }) || block.allSatisfy({ $0 == 0xFF }) {
                break
            }

            blocks.append(block)
        }

        return blocks
    }

    func idKAIReadBlocks(
        _ tag: any FeliCaTagReading,
        service: Data,
        blocks: [UInt8]
    ) async -> [Data]? {
        guard !blocks.isEmpty else {
            return []
        }

        var result: [Data] = []

        for start in stride(from: 0, to: blocks.count, by: 10) {
            let end = min(start + 10, blocks.count)
            let blockList = blocks[start..<end].map {
                Data([0x80, $0])
            }

            let readResult: [Data]? = await withCheckedContinuation { continuation in
                tag.readWithoutEncryption(
                    serviceCodeList: [service],
                    blockList: blockList
                ) { status1, status2, data, error in
                    guard error == nil,
                        status1 == 0,
                        status2 == 0,
                        data.count == blockList.count,
                        data.allSatisfy({ $0.count == 16 })
                    else {
                        continuation.resume(returning: nil)
                        return
                    }

                    continuation.resume(returning: data)
                }
            }

            guard let readResult else {
                return nil
            }

            result.append(contentsOf: readResult)
        }

        return result
    }

    func idKAIInfo(
        _ felicaTag: any FeliCaTagReading,
        data: KAIData
    ) -> ResultCardInfo {
        let idm = felicaTag.currentIDm
            .map { String(format: "%02X", $0) }
            .joined()

        return ResultCardInfo(
            idm: idm,
            name: idKAI.name,
            nameShort: idKAI.scanOption.nameShort,
            currencyType: idKAI.scanOption.currencyType,
            type: "card.idKAI",
            serial: data.serialNumber,
            version: nil,
            validDate: nil,
            issueInfo: IssueInfo(
                region: idKAI.area.rawValue,
                area: "locate.prefecture.Jakarta",
                city: nil,
                issuer: "issue.id.jakarta.issuer.KaiCommuter"
            )
        )
    }
}

struct KAIData {
    let serialNumber: String
    let balance: UInt32
    let lastTransactionAmount: UInt32
    let transactionCounter: UInt32
    let histories: [ResultHistory]

    static func parse(
        idBlock: Data,
        balanceBlock: Data,
        historyBlocks: [Data]
    ) -> KAIData? {
        guard idBlock.count >= 16,
            balanceBlock.count >= 16
        else {
            return nil
        }

        // Data のスライスは開始添字が0とは限らないため、相対位置に正規化する。
        let balanceBlock = Data(Array(balanceBlock))
        let serialBytes = Array(idBlock.prefix(16))

        let serialNumber: String
        if serialBytes.allSatisfy({ $0 >= 0x20 && $0 < 0x7F }) {
            serialNumber = String(
                decoding: serialBytes,
                as: UTF8.self
            )
            .trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            serialNumber =
                serialBytes
                .map { String(format: "%02X", $0) }
                .joined()
        }

        guard let fields = IdKAIProtocol.balance(Array(balanceBlock)) else { return nil }
        let balance = UInt32(fields.balance)
        let lastTransactionAmount = UInt32(fields.lastAmount)
        let transactionCounter = UInt32(fields.counter)

        let histories = historyBlocks.compactMap {
            parseHistory($0)
        }

        return KAIData(
            serialNumber: serialNumber,
            balance: balance,
            lastTransactionAmount: lastTransactionAmount,
            transactionCounter: transactionCounter,
            histories: histories
        )
    }

    private static func parseHistory(_ data: Data) -> ResultHistory? {
        let data = Data(Array(data))
        guard data.count >= 16,
            data[0] != 0
        else {
            return nil
        }

        guard let fields = IdKAIProtocol.history(Array(data)), fields.gate != 0 else { return nil }
        let gateCode = UInt16(fields.gate)
        let processType = UInt8(fields.processType)
        let sequenceNumber = UInt32(fields.transactionId)
        let amount = Int64(fields.amount)

        let date = parseDate(UInt32(fields.timestamp))

        let gateHigh = UInt8((gateCode >> 8) & 0xFF)
        let gateLow = UInt8(gateCode & 0xFF)

        let lineIn: UInt8
        let stationIn: UInt8
        let lineOut: UInt8
        let stationOut: UInt8

        if processType == 0 || processType == 2 {
            lineIn = gateHigh
            stationIn = gateLow
            lineOut = 0
            stationOut = 0
        } else {
            lineIn = 0
            stationIn = 0
            lineOut = gateHigh
            stationOut = gateLow
        }

        return ResultHistory(
            processType: processType,
            date: date,
            balance: Double(amount),
            amount: nil,
            lineIn: lineIn,
            stationIn: stationIn,
            lineOut: lineOut,
            stationOut: stationOut,
            transactionId: Int(sequenceNumber)
        )
    }

    private static func parseDate(_ rawTimestamp: UInt32) -> DateComponents {
        let epoch2000: TimeInterval = 946_684_800
        let epochTransition: UInt32 = 599_616_000

        let offset: TimeInterval =
            rawTimestamp < epochTransition ? -6 * 60 * 60 : 0

        let date = Date(
            timeIntervalSince1970:
                epoch2000 + TimeInterval(rawTimestamp) + offset
        )

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Jakarta")!

        return calendar.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: date
        )
    }
}
