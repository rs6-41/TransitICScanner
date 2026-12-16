import Foundation
import SwiftUI
import CoreNFC

let twICash = CardInfo(
    logo: "twICash",
    name: "cardList.twICash",
    sortName: "cardList.twICash.sortName",
    area: .tw,
    countryCode: ["tw"],
    prefectures: nil,
    regionOption: nil,
    description: "cardList.twICash.description",
    scannedDescription: "twICash.scand.description",
    searchWords: ["cardList.area.tw", "aijinka", "ㄞˋㄐㄧㄣㄎㄚˇ"],
    scanOption: ScanOption(
        id: .twICash,
        nameShort: "twICash.short",
        scanType: .nfc,
        pollingOption: [.iso14443],
        felicaSystemCodes: nil,
        historyCount: 20,
        currencyType: .ntd,
        converter: .twICash,
        scrapingView: nil
    ),
    information: nil,
    sample:
        ResultSample(
            balance: 980.0,
            idm: "7311235747421931",
            type: "",
            history: [
                //TODO: 駅コード例を調べる（暫定的に全て1111）
                // 2: +500TWD 高速鉄道でチャージ 残高1000RMB 2025/19/23 19:21
                ResultHistory(
                    processType: 0x00, date: sampleDay2, balance: 1000, amount: 500, lineIn: 0x11, stationIn: 0x11,
                    lineOut: 0x11, stationOut: 0x11, transactionId: 151, mappingID: "THR"),
                // 3: 20TWD 台北メトロ改札 残高980RMB 2026/1/3 12:58
                ResultHistory(
                    processType: 0x00, date: sampleDay3, balance: 980, amount: 20, lineIn: 0x11, stationIn: 0x11,
                    lineOut: 0x11, stationOut: 0x11, transactionId: 152, mappingID: "TRT"),
            ]
        )
)

extension NFCScannerModel {
    func twICashScan(
        _ tag: NFCTag,
        _ session: NFCTagReaderSession
    ) {
        guard case let .iso7816(isoTag) = tag else {
            session.invalidate(errorMessage: String(localized: "error.smartCardReader.notISO7816"))
            return
        }

        let send: APDUSend = { cla, ins, p1, p2, data, le in
            let apdu = NFCISO7816APDU(
                instructionClass: cla,
                instructionCode: ins,
                p1Parameter: p1,
                p2Parameter: p2,
                data: data,
                expectedResponseLength: le
            )
            return try await withCheckedThrowingContinuation { continuation in
                isoTag.sendCommand(apdu: apdu) { data, sw1, sw2, error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: (data, sw1, sw2))
                    }
                }
            }
        }

        Task {
            do {
                let result = try await twICashResult(using: send)

                await self.completeScan(result, session: session)
            } catch {
                Log.debug(
                    "iCash 2.0 scan error:",
                    error.localizedDescription
                )

                await MainActor.run {
                    session.invalidate(
                        errorMessage: error.localizedDescription
                    )
                }
            }
        }
    }

    func twICashScanExternal(using manager: SmartCardManager) async throws {
        let result = try await manager.withCard { card in
            try await twICashResult(using: manager.apduSender(for: card))
        }
        await MainActor.run { self.result = result }
    }

    private func twICashResult(using send: @escaping APDUSend) async throws -> ScanResult {
        let reader = ICash2Reader(send: send)
        let readResult = try await reader.readCard()

        Log.debug("===== iCash 2.0 =====")
        Log.debug("Card Number:", readResult.cardNumber)
        Log.debug("Balance:", readResult.balance)
        Log.debug("Record Count:", readResult.records.count)

        for record in readResult.records {
            Log.debug(
                "iCash Record:",
                "date=\(String(describing: record.date))",
                "mappingID=\(record.mappingID)",
                "dealer=\(record.dealerName ?? "")",
                "amount=\(record.amount)",
                "code=\(String(format: "%02X", record.transactionCode))"
            )
        }

        let history = twICashMakeHistory(
            records: readResult.records,
            currentBalance: Double(readResult.balance)
        )
        let info = ResultCardInfo(
            idm: readResult.cardNumber,
            name: twICash.name,
            nameShort: twICash.scanOption.nameShort,
            currencyType: twICash.scanOption.currencyType,
            type: "",
            serial: readResult.cardNumber,
            version: nil,
            validDate: nil,
            issueInfo: IssueInfo(region: twICash.area.rawValue, issuer: "issue.tw.issuer.icash")
        )

        return ScanResult(
            balance: Double(readResult.balance),
            isHistory: !history.isEmpty,
            history: history,
            info: info,
            converter: twICash.scanOption.converter,
            isLastHide: false,
            description: twICash.scannedDescription,
            savedAt: Date.now
        )
    }

    private func twICashMakeHistory(
        records: [ICash2Record],
        currentBalance: Double
    ) -> [ResultHistory] {
        let sortedRecords = records.sorted {
            let lhsDate = $0.date ?? Date.distantPast
            let rhsDate = $1.date ?? Date.distantPast

            if lhsDate != rhsDate {
                return lhsDate > rhsDate
            }

            return twICashTransactionID(
                record: $0
            )
                > twICashTransactionID(
                    record: $1
                )
        }

        var currentHistoricalBalance = currentBalance
        var history: [ResultHistory] = []

        for record in sortedRecords {
            let balance = currentHistoricalBalance

            let historyItem = ResultHistory(
                processType: record.transactionCode,
                date: twICashDateComponents(
                    from: record.date
                ),
                balance: balance,
                amount: record.amount == 0
                    ? nil
                    : Double(record.amount),
                lineIn: 0,
                stationIn: 0,
                lineOut: 0,
                stationOut: 0,
                transactionId: twICashTransactionID(
                    record: record
                ),
                mappingID: record.mappingID
            )

            history.append(historyItem)

            currentHistoricalBalance -= Double(record.amount)
        }

        return history
    }

    private func twICashDateComponents(
        from date: Date?
    ) -> DateComponents {
        guard let date else {
            return DateComponents()
        }

        var calendar = Calendar(
            identifier: .gregorian
        )

        guard
            let timeZone = TimeZone(
                identifier: "Asia/Taipei"
            )
        else {
            return DateComponents()
        }

        calendar.timeZone = timeZone

        return calendar.dateComponents(
            [
                .year,
                .month,
                .day,
                .hour,
                .minute,
                .second,
            ],
            from: date
        )
    }

    private func twICashTransactionID(
        record: ICash2Record
    ) -> Int {
        var value = 0

        for byte in record.rawData.prefix(4) {
            value = (value << 8) | Int(byte)
        }

        return value
    }
}

struct ICash2Record {
    let date: Date?
    let mappingID: String
    let dealerName: String?
    let amount: Int64
    let transactionCode: UInt8
    let rawData: Data
}

struct ICash2ReadResult {
    let cardNumber: String
    let balance: Int32
    let records: [ICash2Record]
}

enum ICash2ReaderError: LocalizedError {
    case invalidResponse
    case unexpectedStatus(UInt8, UInt8)
    case invalidLength
    case invalidRecordLength
    case invalidData
    case communicationError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "NFCレスポンスが不正です。"

        case .unexpectedStatus(let sw1, let sw2):
            return String(
                format: "カードからエラーが返されました: %02X %02X",
                sw1,
                sw2
            )

        case .invalidLength:
            return "カードから返されたデータ長が不正です。"

        case .invalidRecordLength:
            return "取引履歴のデータ長が不正です。"

        case .invalidData:
            return "カードデータが不正です。"

        case .communicationError(let error):
            return "NFC通信エラー: \(error.localizedDescription)"
        }
    }
}

final class ICash2Reader {
    private let send: APDUSend

    init(send: @escaping APDUSend) {
        self.send = send
    }

    func readCard() async throws -> ICash2ReadResult {
        try await selectAID()

        let cardNumberData = try await readDataFreeKey(
            file: TwICashProtocol.numberPayload[0],
            length: TwICashProtocol.numberPayload[4]
        )

        let cardNumber = cardNumberData.hexString

        let balanceData = try await getValueFreeKey(
            file: TwICashProtocol.balancePayload[0]
        )

        guard balanceData.count == 4 else {
            throw ICash2ReaderError.invalidLength
        }

        guard let fields = TwICashProtocol.balance(Array(balanceData)) else {
            throw ICash2ReaderError.invalidLength
        }
        let balance = Int32(fields.balance)

        let recordsData = try await readRecentRecords()
        let records = parseRecentRecords(recordsData)

        return ICash2ReadResult(
            cardNumber: cardNumber,
            balance: balance,
            records: records
        )
    }

    private func selectAID() async throws {
        let response = try await transmit(
            instructionClass: TwICashProtocol.selectHeader[0],
            instructionCode: TwICashProtocol.selectHeader[1],
            p1: TwICashProtocol.selectHeader[2],
            p2: TwICashProtocol.selectHeader[3],
            data: Data(TwICashProtocol.selectPayload),
            expectedResponseLength: TwICashProtocol.selectLe
        )

        try checkStatus(response)
    }

    private func readDataFreeKey(
        file: UInt8,
        length: UInt8
    ) async throws -> Data {
        let data = Data([
            file,
            0x00,
            0x00,
            0x00,
            length,
            0x00,
            0x00,
        ])

        let response = try await transmit(
            instructionClass: TwICashProtocol.numberHeader[0],
            instructionCode: TwICashProtocol.numberHeader[1],
            p1: TwICashProtocol.numberHeader[2],
            p2: TwICashProtocol.numberHeader[3],
            data: data,
            expectedResponseLength: TwICashProtocol.numberLe
        )

        try checkStatus(response)

        guard response.data.count == Int(length) else {
            throw ICash2ReaderError.invalidLength
        }

        return response.data
    }

    private func getValueFreeKey(
        file: UInt8
    ) async throws -> Data {
        let data = Data([
            file
        ])

        let response = try await transmit(
            instructionClass: TwICashProtocol.balanceHeader[0],
            instructionCode: TwICashProtocol.balanceHeader[1],
            p1: TwICashProtocol.balanceHeader[2],
            p2: TwICashProtocol.balanceHeader[3],
            data: data,
            expectedResponseLength: TwICashProtocol.balanceLe
        )

        try checkStatus(response)

        guard response.data.count == 4 else {
            throw ICash2ReaderError.invalidLength
        }

        return response.data
    }

    private func readRecentRecords() async throws -> Data {
        let data = Data(TwICashProtocol.recordsPayload)

        var response = try await transmit(
            instructionClass: TwICashProtocol.recordsHeader[0],
            instructionCode: TwICashProtocol.recordsHeader[1],
            p1: TwICashProtocol.recordsHeader[2],
            p2: TwICashProtocol.recordsHeader[3],
            data: data,
            expectedResponseLength: TwICashProtocol.recordsLe
        )

        var result = Data()
        result.append(response.data)

        while response.statusWord1 == 0x91 && response.statusWord2 == 0xAF {
            response = try await transmit(
                instructionClass: TwICashProtocol.moreHeader[0],
                instructionCode: TwICashProtocol.moreHeader[1],
                p1: TwICashProtocol.moreHeader[2],
                p2: TwICashProtocol.moreHeader[3],
                data: Data(),
                expectedResponseLength: TwICashProtocol.moreLe
            )

            result.append(response.data)
        }

        guard response.statusWord1 == 0x91 && response.statusWord2 == 0x00 else {
            throw ICash2ReaderError.unexpectedStatus(
                response.statusWord1,
                response.statusWord2
            )
        }

        guard result.count % 51 == 0 else {
            throw ICash2ReaderError.invalidRecordLength
        }

        return result
    }

    private struct Response {
        let data: Data
        let statusWord1: UInt8
        let statusWord2: UInt8
    }

    private func transmit(
        instructionClass: UInt8,
        instructionCode: UInt8,
        p1: UInt8,
        p2: UInt8,
        data: Data,
        expectedResponseLength: Int
    ) async throws -> Response {
        let response: (Data, UInt8, UInt8)
        do {
            response = try await send(
                instructionClass,
                instructionCode,
                p1,
                p2,
                data,
                expectedResponseLength
            )
        } catch let error as ICash2ReaderError {
            throw error
        } catch {
            throw ICash2ReaderError.communicationError(error)
        }

        return Response(
            data: response.0,
            statusWord1: response.1,
            statusWord2: response.2
        )
    }

    private func checkStatus(
        _ response: Response
    ) throws {
        guard response.statusWord1 == 0x91 && response.statusWord2 == 0x00 else {
            throw ICash2ReaderError.unexpectedStatus(
                response.statusWord1,
                response.statusWord2
            )
        }
    }

    private func parseRecentRecords(
        _ data: Data
    ) -> [ICash2Record] {
        guard data.count % 51 == 0 else {
            return []
        }

        let recordCount = data.count / 51
        var records: [ICash2Record] = []

        guard recordCount > 0 else {
            return records
        }

        for index in stride(
            from: recordCount - 1,
            through: 0,
            by: -1
        ) {
            let start = index * 51
            let end = start + 51

            let recordData = Data(
                data[start..<end]
            )

            let date = parseRecordDate(recordData)

            let mappingID =
                String(
                    bytes: [
                        recordData[19],
                        recordData[20],
                        recordData[21],
                    ],
                    encoding: .ascii
                ) ?? ""

            let dealerBytes = Data(
                recordData[22...32]
            )

            let dealerName = String(
                data: dealerBytes,
                encoding: .ascii
            )?
            .trimmingCharacters(
                in: .controlCharacters
            )
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )

            let transactionCode = recordData[38]

            let rawAmount = parseAmount(
                recordData[43],
                recordData[44],
                recordData[45],
                recordData[46]
            )

            let amount: Int64

            if rawAmount == 0 {
                amount = 0
            } else if isNegativeTransaction(
                transactionCode
            ) {
                amount = -rawAmount
            } else {
                amount = rawAmount
            }

            records.append(
                ICash2Record(
                    date: date,
                    mappingID: mappingID,
                    dealerName: dealerName,
                    amount: amount,
                    transactionCode: transactionCode,
                    rawData: recordData
                )
            )
        }

        return records
    }

    private func parseRecordDate(
        _ recordData: Data
    ) -> Date? {
        guard recordData.count >= 11 else {
            return nil
        }

        let year = decimalValueFromHexBytes(
            recordData[4],
            recordData[5]
        )

        let month = decimalValueFromHexBytes(
            recordData[6]
        )

        let day = decimalValueFromHexBytes(
            recordData[7]
        )

        let hour = decimalValueFromHexBytes(
            recordData[8]
        )

        let minute = decimalValueFromHexBytes(
            recordData[9]
        )

        let second = decimalValueFromHexBytes(
            recordData[10]
        )

        guard year >= 1,
            month >= 1,
            month <= 12,
            day >= 1,
            day <= 31,
            hour >= 0,
            hour <= 23,
            minute >= 0,
            minute <= 59,
            second >= 0,
            second <= 59
        else {
            return nil
        }

        var calendar = Calendar(
            identifier: .gregorian
        )

        guard
            let timeZone = TimeZone(
                identifier: "Asia/Taipei"
            )
        else {
            return nil
        }

        calendar.timeZone = timeZone

        var components = DateComponents()
        components.calendar = calendar
        components.timeZone = timeZone
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = second

        return calendar.date(
            from: components
        )
    }

    private func parseAmount(
        _ byte0: UInt8,
        _ byte1: UInt8,
        _ byte2: UInt8,
        _ byte3: UInt8
    ) -> Int64 {
        let hexString = String(
            format: "%02X%02X%02X%02X",
            byte0,
            byte1,
            byte2,
            byte3
        )

        return Int64(hexString) ?? 0
    }

    private func decimalValueFromHexBytes(
        _ bytes: UInt8...
    ) -> Int {
        let hexString =
            bytes
            .map {
                String(
                    format: "%02X",
                    $0
                )
            }
            .joined()

        return Int(hexString) ?? 0
    }

    private func isNegativeTransaction(
        _ transactionCode: UInt8
    ) -> Bool {
        switch transactionCode {
        case 0x00...0x15:
            return true
        case 0x48:
            return true
        case 0x49:
            return true
        case 0x51:
            return true
        case 0x54:
            return true
        default:
            return false
        }
    }
}

private extension Data {
    var hexString: String {
        map {
            String(
                format: "%02X",
                $0
            )
        }
        .joined()
    }
}
