import SwiftUI
import Foundation
import CoreNFC

//MARK: エヌタスカード
let jpNplus = CardInfo(
    logo: "jpNplus",
    name: "cardList.jpNplus",
    sortName: "cardList.jpNplus.sortName",
    area: .jp,
    countryCode: ["jp"],
    prefectures: ["Nagasaki"],
    regionOption: nil,
    description: "cardList.jpNplus.description",
    scannedDescription: "jpIC.scand.description",
    searchWords: ["locate.prefecture.Nagasaki", "ながさき", "ナガサキ", "nagasaki", "Tカード", "県営バス"],
    scanOption: ScanOption(
        id: .jpNplus,
        nameShort: "jpNplus.short",
        scanType: .nfc,
        pollingOption: [.iso18092],
        felicaSystemCodes: ["93EC"],
        historyCount: 20,
        currencyType: .jpy,
        converter: .jpNplus,
        scrapingView: nil
    ),
    information: nil,
    sample:
        ResultSample(
            balance: 2300.0,
            idm: "01100A9183740114",
            type: "",
            history: [
                //TODO: 駅コード例を調べる（暫定的に全て1111）
                // 1: 新規発行 残高1500円 2025/19/23 19:21
                ResultHistory(
                    processType: 0x50, date: sampleDay2, balance: 1500, amount: nil, lineIn: 0x11, stationIn: 0x11,
                    lineOut: 0x11, stationOut: 0x11, transactionId: 151),
                // 2: チャージ 残高2500円 2025/19/23 19:21
                ResultHistory(
                    processType: 0x50, date: sampleDay2, balance: 2500, amount: nil, lineIn: 0x11, stationIn: 0x11,
                    lineOut: 0x11, stationOut: 0x11, transactionId: 152),
                // 3: バス 残高2300円 2026/1/3 12:58
                ResultHistory(
                    processType: 0x40, date: sampleDay3, balance: 2300, amount: nil, lineIn: 0x11, stationIn: 0x11,
                    lineOut: 0x11, stationOut: 0x11, transactionId: 153),
            ]
        )
)

//カードの読み取り処理
extension NFCScannerModel {

    func jpNplusRead(_ felicaTag: any FeliCaTagReading) async -> ScanResult? {
        guard let balance = await jpNplusBalance(felicaTag) else { return nil }

        let history = await jpNplusHistory(
            felicaTag,
            count: self.scanOption.historyCount
        )

        let info = await jpNplusInfo(felicaTag)

        return ScanResult(
            balance: Double(balance),
            isHistory: true,
            history: history,
            info: info,
            converter: jpNplus.scanOption.converter,
            isLastHide: true,
            description: jpNplus.scannedDescription,
            savedAt: Date.now
        )
    }

    //MARK: 残高を取得する
    func jpNplusBalance(_ felicaTag: any FeliCaTagReading) async -> Int? {
        await withCheckedContinuation { continuation in
            let serviceCode = Data(JpNplusProtocol.balanceService)
            let blockList = JpNplusProtocol.balanceBlocks(1).flatMap { $0 }.map { Data($0) }

            felicaTag.readWithoutEncryption(serviceCodeList: [serviceCode], blockList: blockList) {
                [weak self] status1, status2, blockData, error in
                Task { @MainActor in
                    if let error = error {
                        Log.debug("Read error: \(error)")
                        self?.session?.invalidate(errorMessage: error.localizedDescription)
                        continuation.resume(returning: nil)
                        return
                    }

                    guard status1 == 0x00, status2 == 0x00 else {
                        self?.session?.invalidate(
                            errorMessage: String(
                                localized: "scanner.coreNFC.scanning.error.statusFlag,s1:\(status1), s2:\(status2)"))
                        continuation.resume(returning: nil)
                        return
                    }

                    guard let data = blockData.first, let fields = JpNplusProtocol.balance(Array(data)) else {
                        continuation.resume(returning: nil)
                        return
                    }

                    Log.debug("エヌタス：\(data)")

                    let balance = fields.balance
                    continuation.resume(returning: Int(balance))
                }
            }
        }
    }

    //MARK: 履歴を取得する
    func jpNplusHistory(_ felicaTag: any FeliCaTagReading, count: Int = 20) async -> [ResultHistory]? {
        await withCheckedContinuation { continuation in
            let serviceCode = Data(JpNplusProtocol.historyService)
            let blockLists = JpNplusProtocol.historyBlocks(max(count, 1)).map { chunk in
                chunk.map { Data($0) }
            }

            @MainActor
            func readBlocks(_ blockList: [Data], completion: @escaping @MainActor @Sendable ([Data]?) -> Void) {
                felicaTag.readWithoutEncryption(
                    serviceCodeList: [serviceCode],
                    blockList: blockList
                ) { status1, status2, blockData, error in
                    Task { @MainActor in
                        Log.debug("History status:", status1, status2, "count:", blockData.count)
                        guard error == nil,
                            status1 == 0x00,
                            status2 == 0x00
                        else {
                            completion(nil)
                            return
                        }

                        completion(blockData)
                    }
                }
            }

            @MainActor
            func readNext(_ index: Int, result: [Data]) {
                if index >= blockLists.count {
                    for (index, data) in result.enumerated() {
                        let bytes = [UInt8](data)
                        let hex = bytes.map { String(format: "%02X", $0) }.joined(separator: " ")
                        Log.debug(String(format: "[%02d] %@", index, hex))
                    }
                    let history = result.compactMap { data -> ResultHistory? in
                        let bytes = [UInt8](data)

                        //異常・空データを弾く
                        guard bytes.count == 16 else {
                            return nil
                        }
                        if bytes.allSatisfy({ $0 == 0 }) {
                            return nil
                        }
                        Log.debug("bytes:\(bytes)")

                        //解析
                        guard let fields = JpNplusProtocol.history(bytes) else { return nil }
                        let balance = Double(fields.balance)
                        let date = DateComponents(
                            year: fields.year, month: fields.month, day: fields.day,
                            hour: fields.hour, minute: fields.minute, second: fields.second
                        )

                        // カード内に連番がないため、日時・種別・残高から取引IDを作る
                        return ResultHistory(
                            processType: UInt8(fields.processType),
                            date: date,
                            balance: balance,
                            amount: nil,
                            lineIn: 0,
                            stationIn: 0,
                            lineOut: 0,
                            stationOut: 0,
                            transactionId: ResultHistory.makeTransactionID(
                                date: date,
                                processType: UInt8(fields.processType),
                                balance: Int(balance)
                            )
                        )
                    }

                    continuation.resume(returning: history)
                    return
                }

                readBlocks(blockLists[index]) { blockData in
                    guard let blockData else {
                        continuation.resume(returning: nil)
                        return
                    }

                    readNext(index + 1, result: result + blockData)
                }
            }

            readNext(0, result: [])
        }
    }

    //MARK: カード情報を取得する
    func jpNplusInfo(_ felicaTag: any FeliCaTagReading) async -> ResultCardInfo? {

        let idm = felicaTag.currentIDm
            .map { String(format: "%02X", $0) }
            .joined()

        return ResultCardInfo(
            idm: idm,
            name: jpNplus.name,
            nameShort: jpNplus.scanOption.nameShort,
            currencyType: jpNplus.scanOption.currencyType,
            type: "",
            serial: nil,
            version: nil,
            validDate: nil,
            issueInfo: IssueInfo(
                region: jpDoCard.area.rawValue, area: "locate.prefecture.Nagasaki",
                issuer: "issue.jp.nagasaki.issuer.ntasu")
        )
    }

    func jpNplusRead(
        _ tag: any FeliCaTagReading,
        service: Data,
        blocks: [UInt8]
    ) async -> [Data]? {

        await withCheckedContinuation { continuation in
            let blockList = blocks.map {
                Data([0x80, $0])
            }
            tag.readWithoutEncryption(
                serviceCodeList: [service],
                blockList: blockList
            ) { status1, status2, data, error in

                guard error == nil,
                    status1 == 0,
                    status2 == 0
                else {

                    continuation.resume(returning: nil)
                    return
                }

                continuation.resume(
                    returning: data
                )
            }
        }
    }

    func jpNplusReadMultiple(
        _ tag: any FeliCaTagReading,
        service: Data,
        count: Int
    ) async -> [Data]? {

        await withCheckedContinuation { continuation in

            let blockList = (0..<count).map {
                Data([0x80, UInt8($0)])
            }

            tag.readWithoutEncryption(
                serviceCodeList: [service],
                blockList: blockList
            ) { status1, status2, data, error in

                guard error == nil,
                    status1 == 0x00,
                    status2 == 0x00
                else {
                    continuation.resume(returning: nil)
                    return
                }

                continuation.resume(returning: data)
            }
        }
    }
}
