nonisolated enum TransitAPDU {
    static func encode(_ header: [UInt8], payload: [UInt8], le: Int) -> [UInt8]? {
        guard header.count == 4, payload.count <= 255, (1...256).contains(le) else { return nil }
        var bytes = header
        if !payload.isEmpty {
            bytes.append(UInt8(payload.count))
            bytes.append(contentsOf: payload)
        }
        bytes.append(UInt8(le % 256))
        return bytes
    }
}

nonisolated enum JpICProtocol {
    static let balanceService: [UInt8] = [0x8B, 0x00]
    static let balanceStart = 0
    static let balanceCount = 1
    static let balanceBatch = 1
    static let historyService: [UInt8] = [0x0F, 0x09]
    static let historyStart = 0
    static let historyCount = 20
    static let historyBatch = 10
    static func balanceBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), balanceCount)
        return stride(from: 0, to: count, by: balanceBatch).map { start in
            (start..<min(start + balanceBatch, count)).map { [UInt8(0x80), UInt8(balanceStart + $0)] }
        }
    }
    static func historyBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), historyCount)
        return stride(from: 0, to: count, by: historyBatch).map { start in
            (start..<min(start + historyBatch, count)).map { [UInt8(0x80), UInt8(historyStart + $0)] }
        }
    }

    struct BalanceFields {
        let balance: Int
    }

    static func balance(_ b: [UInt8]) -> BalanceFields? {
        guard b.count >= 16 else { return nil }
        let balance = (Int(b[12]) * 256 + Int(b[11]))
        return BalanceFields(
            balance: balance
        )
    }

    struct HistoryFields {
        let processType: Int
        let packedDate: Int
        let lineIn: Int
        let stationIn: Int
        let lineOut: Int
        let stationOut: Int
        let balance: Int
        let transactionId: Int
        let year: Int
        let month: Int
        let day: Int
    }

    static func history(_ b: [UInt8]) -> HistoryFields? {
        guard b.count >= 16 else { return nil }
        let processType = Int(b[1])
        let packedDate = (Int(b[4]) * 256 + Int(b[5]))
        let lineIn = Int(b[6])
        let stationIn = Int(b[7])
        let lineOut = Int(b[8])
        let stationOut = Int(b[9])
        let balance = (Int(b[11]) * 256 + Int(b[10]))
        let transactionId = (Int(b[13]) * 256 + Int(b[14]))
        return HistoryFields(
            processType: processType,
            packedDate: packedDate,
            lineIn: lineIn,
            stationIn: stationIn,
            lineOut: lineOut,
            stationOut: stationOut,
            balance: balance,
            transactionId: transactionId,
            year: 2000 + (packedDate >> 9),
            month: (packedDate >> 5) & 15,
            day: packedDate & 31
        )
    }
}

nonisolated enum JpNplusProtocol {
    static let balanceService: [UInt8] = [0x8B, 0x40]
    static let balanceStart = 1
    static let balanceCount = 1
    static let balanceBatch = 1
    static let historyService: [UInt8] = [0xCF, 0x80]
    static let historyStart = 0
    static let historyCount = 20
    static let historyBatch = 10
    static func balanceBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), balanceCount)
        return stride(from: 0, to: count, by: balanceBatch).map { start in
            (start..<min(start + balanceBatch, count)).map { [UInt8(0x80), UInt8(balanceStart + $0)] }
        }
    }
    static func historyBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), historyCount)
        return stride(from: 0, to: count, by: historyBatch).map { start in
            (start..<min(start + historyBatch, count)).map { [UInt8(0x80), UInt8(historyStart + $0)] }
        }
    }

    struct BalanceFields {
        let balance: Int
    }

    static func balance(_ b: [UInt8]) -> BalanceFields? {
        guard b.count >= 16 else { return nil }
        let balance = (Int(b[6]) * 256 + Int(b[5]))
        return BalanceFields(
            balance: balance
        )
    }

    struct HistoryFields {
        let packedDate: Int
        let hour: Int
        let minute: Int
        let second: Int
        let processType: Int
        let balance: Int
        let year: Int
        let month: Int
        let day: Int
    }

    static func history(_ b: [UInt8]) -> HistoryFields? {
        guard b.count >= 16 else { return nil }
        let packedDate = (Int(b[0]) * 256 + Int(b[1]))
        let hour = Int(b[2])
        let minute = Int(b[3])
        let second = Int(b[4])
        let processType = Int(b[13])
        let balance = (Int(b[14]) * 256 + Int(b[15]))
        return HistoryFields(
            packedDate: packedDate,
            hour: hour,
            minute: minute,
            second: second,
            processType: processType,
            balance: balance,
            year: 2000 + (packedDate >> 9),
            month: (packedDate >> 5) & 15,
            day: packedDate & 31
        )
    }
}

nonisolated enum JpOKICAProtocol {
    static let historyService: [UInt8] = [0x8F, 0x02]
    static let historyStart = 0
    static let historyCount = 20
    static let historyBatch = 10
    static func historyBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), historyCount)
        return stride(from: 0, to: count, by: historyBatch).map { start in
            (start..<min(start + historyBatch, count)).map { [UInt8(0x80), UInt8(historyStart + $0)] }
        }
    }

    struct HistoryFields {
        let processType4: Int
        let processType: Int
        let packedDate: Int
        let lineIn: Int
        let stationIn: Int
        let lineOut: Int
        let stationOut: Int
        let balance: Int
        let transactionId: Int
        let year: Int
        let month: Int
        let day: Int
    }

    static func history(_ b: [UInt8]) -> HistoryFields? {
        guard b.count >= 16 else { return nil }
        let processType4 = (((Int(b[0]) * 256 + Int(b[1])) * 256 + Int(b[2])) * 256 + Int(b[3]))
        let processType = Int(b[1])
        let packedDate = (Int(b[4]) * 256 + Int(b[5]))
        let lineIn = Int(b[6])
        let stationIn = Int(b[7])
        let lineOut = Int(b[8])
        let stationOut = Int(b[9])
        let balance = (Int(b[11]) * 256 + Int(b[10]))
        let transactionId = (Int(b[13]) * 256 + Int(b[14]))
        return HistoryFields(
            processType4: processType4,
            processType: processType,
            packedDate: packedDate,
            lineIn: lineIn,
            stationIn: stationIn,
            lineOut: lineOut,
            stationOut: stationOut,
            balance: balance,
            transactionId: transactionId,
            year: 2000 + (packedDate >> 9),
            month: (packedDate >> 5) & 15,
            day: packedDate & 31
        )
    }
}

nonisolated enum JpDoCardProtocol {
    static let historyService: [UInt8] = [0x0F, 0x01]
    static let historyStart = 0
    static let historyCount = 20
    static let historyBatch = 1
    static let issueService: [UInt8] = [0x4B, 0x00]
    static let issueStart = 0
    static let issueCount = 1
    static let issueBatch = 1
    static func historyBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), historyCount)
        return stride(from: 0, to: count, by: historyBatch).map { start in
            (start..<min(start + historyBatch, count)).map { [UInt8(0x80), UInt8(historyStart + $0)] }
        }
    }
    static func issueBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), issueCount)
        return stride(from: 0, to: count, by: issueBatch).map { start in
            (start..<min(start + issueBatch, count)).map { [UInt8(0x80), UInt8(issueStart + $0)] }
        }
    }

    struct BalanceFields {
        let balance: Int
    }

    static func balance(_ b: [UInt8]) -> BalanceFields? {
        guard b.count >= 16 else { return nil }
        let balance = (Int(b[14]) * 256 + Int(b[15]))
        return BalanceFields(
            balance: balance
        )
    }

    struct HistoryFields {
        let month: Int
        let day: Int
        let lineIn: Int
        let stationIn: Int
        let dateRaw: Int
        let lineOut: Int
        let stationOut: Int
        let transactionId: Int
        let processType: Int
        let balance: Int
    }

    static func history(_ b: [UInt8]) -> HistoryFields? {
        guard b.count >= 16 else { return nil }
        let month = Int(b[0])
        let day = Int(b[1])
        let lineIn = Int(b[2])
        let stationIn = Int(b[3])
        let dateRaw = (Int(b[4]) * 256 + Int(b[5]))
        let lineOut = Int(b[6])
        let stationOut = Int(b[7])
        let transactionId = Int(b[11])
        let processType = Int(b[12])
        let balance = (Int(b[14]) * 256 + Int(b[15]))
        return HistoryFields(
            month: month,
            day: day,
            lineIn: lineIn,
            stationIn: stationIn,
            dateRaw: dateRaw,
            lineOut: lineOut,
            stationOut: stationOut,
            transactionId: transactionId,
            processType: processType,
            balance: balance
        )
    }
}

nonisolated enum JpRapicaProtocol {
    static let issueService: [UInt8] = [0x0B, 0x00]
    static let issueStart = 0
    static let issueCount = 1
    static let issueBatch = 1
    static let attributeService: [UInt8] = [0x4B, 0x00]
    static let attributeStart = 0
    static let attributeCount = 2
    static let attributeBatch = 2
    static let historyService: [UInt8] = [0x8F, 0x00]
    static let historyStart = 0
    static let historyCount = 16
    static let historyBatch = 8
    static func issueBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), issueCount)
        return stride(from: 0, to: count, by: issueBatch).map { start in
            (start..<min(start + issueBatch, count)).map { [UInt8(0x80), UInt8(issueStart + $0)] }
        }
    }
    static func attributeBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), attributeCount)
        return stride(from: 0, to: count, by: attributeBatch).map { start in
            (start..<min(start + attributeBatch, count)).map { [UInt8(0x80), UInt8(attributeStart + $0)] }
        }
    }
    static func historyBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), historyCount)
        return stride(from: 0, to: count, by: historyBatch).map { start in
            (start..<min(start + historyBatch, count)).map { [UInt8(0x80), UInt8(historyStart + $0)] }
        }
    }

    struct AttributeFields {
        let balance: Int
        let premium: Int
    }

    static func attribute(_ b: [UInt8]) -> AttributeFields? {
        guard b.count >= 16 else { return nil }
        let balance = (Int(b[4]) * 256 + Int(b[5]))
        let premium = (Int(b[6]) * 256 + Int(b[7]))
        return AttributeFields(
            balance: balance,
            premium: premium
        )
    }

    struct HistoryFields {
        let stamp: Int
        let processType4: Int
        let processType: Int
        let balance: Int
        let month: Int
        let hour: Int
        let day: Int
        let minute: Int
    }

    static func history(_ b: [UInt8]) -> HistoryFields? {
        guard b.count >= 16 else { return nil }
        let stamp = ((Int(b[0]) * 256 + Int(b[1])) * 256 + Int(b[2]))
        let processType4 = (((Int(b[3]) * 256 + Int(b[4])) * 256 + Int(b[5])) * 256 + Int(b[6]))
        let processType = Int(b[12])
        let balance = (Int(b[14]) * 256 + Int(b[15]))
        let md = stamp >> 12
        let hm = stamp & 4095
        return HistoryFields(
            stamp: stamp,
            processType4: processType4,
            processType: processType,
            balance: balance,
            month: md / 100,
            hour: hm / 100,
            day: md % 100,
            minute: hm % 100
        )
    }
}

nonisolated enum HkOctopusProtocol {
    static let balanceService: [UInt8] = [0x17, 0x01]
    static let balanceStart = 0
    static let balanceCount = 1
    static let balanceBatch = 1
    static func balanceBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), balanceCount)
        return stride(from: 0, to: count, by: balanceBatch).map { start in
            (start..<min(start + balanceBatch, count)).map { [UInt8(0x80), UInt8(balanceStart + $0)] }
        }
    }

    struct BalanceFields {
        let raw: Int
        let balanceTenths: Int
    }

    static func balance(_ b: [UInt8]) -> BalanceFields? {
        guard b.count >= 4 else { return nil }
        let raw = (((Int(b[0]) * 256 + Int(b[1])) * 256 + Int(b[2])) * 256 + Int(b[3]))
        return BalanceFields(
            raw: raw,
            balanceTenths: raw >= 500 ? raw - 500 : 0
        )
    }
}

nonisolated enum IdKAIProtocol {
    static let identityService: [UInt8] = [0x0B, 0x30]
    static let identityStart = 0
    static let identityCount = 1
    static let identityBatch = 1
    static let balanceService: [UInt8] = [0x17, 0x10]
    static let balanceStart = 0
    static let balanceCount = 1
    static let balanceBatch = 1
    static let historyService: [UInt8] = [0x0F, 0x20]
    static let historyStart = 0
    static let historyCount = 20
    static let historyBatch = 1
    static func identityBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), identityCount)
        return stride(from: 0, to: count, by: identityBatch).map { start in
            (start..<min(start + identityBatch, count)).map { [UInt8(0x80), UInt8(identityStart + $0)] }
        }
    }
    static func balanceBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), balanceCount)
        return stride(from: 0, to: count, by: balanceBatch).map { start in
            (start..<min(start + balanceBatch, count)).map { [UInt8(0x80), UInt8(balanceStart + $0)] }
        }
    }
    static func historyBlocks(_ limit: Int) -> [[[UInt8]]] {
        let count = min(max(0, limit), historyCount)
        return stride(from: 0, to: count, by: historyBatch).map { start in
            (start..<min(start + historyBatch, count)).map { [UInt8(0x80), UInt8(historyStart + $0)] }
        }
    }

    struct BalanceFields {
        let balance: Int
        let lastAmount: Int
        let counter: Int
    }

    static func balance(_ b: [UInt8]) -> BalanceFields? {
        guard b.count >= 16 else { return nil }
        let balance = (((Int(b[3]) * 256 + Int(b[2])) * 256 + Int(b[1])) * 256 + Int(b[0]))
        let lastAmount = (((Int(b[7]) * 256 + Int(b[6])) * 256 + Int(b[5])) * 256 + Int(b[4]))
        let counter = ((Int(b[13]) * 256 + Int(b[14])) * 256 + Int(b[15]))
        return BalanceFields(
            balance: balance,
            lastAmount: lastAmount,
            counter: counter
        )
    }

    struct HistoryFields {
        let timestamp: Int
        let rawAmount: Int
        let gate: Int
        let processType: Int
        let transactionId: Int
        let amount: Int
    }

    static func history(_ b: [UInt8]) -> HistoryFields? {
        guard b.count >= 16 else { return nil }
        let timestamp = (((Int(b[0]) * 256 + Int(b[1])) * 256 + Int(b[2])) * 256 + Int(b[3]))
        let rawAmount = (((Int(b[4]) * 256 + Int(b[5])) * 256 + Int(b[6])) * 256 + Int(b[7]))
        let gate = (Int(b[8]) * 256 + Int(b[9]))
        let processType = Int(b[12])
        let transactionId = ((Int(b[13]) * 256 + Int(b[14])) * 256 + Int(b[15]))
        return HistoryFields(
            timestamp: timestamp,
            rawAmount: rawAmount,
            gate: gate,
            processType: processType,
            transactionId: transactionId,
            amount: processType == 1 ? rawAmount : -rawAmount
        )
    }
}

nonisolated enum CnTunionProtocol {
    static let balanceHeader: [UInt8] = [0x80, 0x5C, 0x00, 0x02]
    static let balancePayload: [UInt8] = []
    static let balanceLe = 4
    static let selectHeader: [UInt8] = [0x00, 0xA4, 0x04, 0x00]
    static let selectPayload: [UInt8] = [0xA0, 0x00, 0x00, 0x06, 0x32, 0x01, 0x01, 0x05]
    static let selectLe = 256
    static let alternateHeader: [UInt8] = [0x00, 0xA4, 0x04, 0x00]
    static let alternatePayload: [UInt8] = [0xA0, 0x00, 0x00, 0x06, 0x32, 0x01, 0x01, 0x06]
    static let alternateLe = 256
    static let directoryHeader: [UInt8] = [0x00, 0xA4, 0x04, 0x00]
    static let directoryPayload: [UInt8] = [
        0x32, 0x50, 0x41, 0x59, 0x2E, 0x53, 0x59, 0x53, 0x2E, 0x44, 0x44, 0x46, 0x30, 0x31,
    ]
    static let directoryLe = 256
    static let managementHeader: [UInt8] = [0x00, 0xB0, 0x97, 0x00]
    static let managementPayload: [UInt8] = []
    static let managementLe = 60
    static let transactionHeader: [UInt8] = [0x00, 0xB2, 0x01, 0xC4]
    static let transactionPayload: [UInt8] = []
    static let transactionLe = 256
    static let tripHeader: [UInt8] = [0x00, 0xB2, 0x01, 0xF4]
    static let tripPayload: [UInt8] = []
    static let tripLe = 256

    struct TransactionFields {
        let sequence: Int
        let rawAmount: Int
        let processType: Int
        let year: Int
        let month: Int
        let day: Int
        let hour: Int
        let minute: Int
        let second: Int
        let transactionId: Int
        let amountCents: Int
    }

    static func transaction(_ b: [UInt8]) -> TransactionFields? {
        guard b.count >= 23 else { return nil }
        let sequence = (Int(b[0]) * 256 + Int(b[1]))
        let rawAmount = (((Int(b[5]) * 256 + Int(b[6])) * 256 + Int(b[7])) * 256 + Int(b[8]))
        let processType = Int(b[9])
        let yearPart0 = (Int(b[16]) / 16 * 10 + Int(b[16]) % 16)
        let yearPart1 = yearPart0 * 100 + (Int(b[17]) / 16 * 10 + Int(b[17]) % 16)
        let year = yearPart1
        let month = (Int(b[18]) / 16 * 10 + Int(b[18]) % 16)
        let day = (Int(b[19]) / 16 * 10 + Int(b[19]) % 16)
        let hour = (Int(b[20]) / 16 * 10 + Int(b[20]) % 16)
        let minute = (Int(b[21]) / 16 * 10 + Int(b[21]) % 16)
        let second = (Int(b[22]) / 16 * 10 + Int(b[22]) % 16)
        let amountCentsCondition = processType == 6 || processType == 9
        return TransactionFields(
            sequence: sequence,
            rawAmount: rawAmount,
            processType: processType,
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second,
            transactionId: 100000 + sequence,
            amountCents: amountCentsCondition ? -rawAmount : (processType == 1 || processType == 2 ? rawAmount : 0)
        )
    }

    struct TripFields {
        let processType: Int
        let tripId: Int
        let rawAmount: Int
        let balanceCents: Int
        let year: Int
        let month: Int
        let day: Int
        let hour: Int
        let minute: Int
        let second: Int
        let transactionId: Int
        let amountCents: Int
    }

    static func trip(_ b: [UInt8]) -> TripFields? {
        guard b.count >= 48 else { return nil }
        let processType = Int(b[0])
        let tripId = (Int(b[1]) * 256 + Int(b[2]))
        let rawAmount = (((Int(b[17]) * 256 + Int(b[18])) * 256 + Int(b[19])) * 256 + Int(b[20]))
        let balanceCentsBits = (((Int(b[21]) * 256 + Int(b[22])) * 256 + Int(b[23])) * 256 + Int(b[24]))
        let balanceCents = balanceCentsBits >= 2147483648 ? balanceCentsBits - 4294967296 : balanceCentsBits
        let yearPart0 = (Int(b[25]) / 16 * 10 + Int(b[25]) % 16)
        let yearPart1 = yearPart0 * 100 + (Int(b[26]) / 16 * 10 + Int(b[26]) % 16)
        let year = yearPart1
        let month = (Int(b[27]) / 16 * 10 + Int(b[27]) % 16)
        let day = (Int(b[28]) / 16 * 10 + Int(b[28]) % 16)
        let hour = (Int(b[29]) / 16 * 10 + Int(b[29]) % 16)
        let minute = (Int(b[30]) / 16 * 10 + Int(b[30]) % 16)
        let second = (Int(b[31]) / 16 * 10 + Int(b[31]) % 16)
        return TripFields(
            processType: processType,
            tripId: tripId,
            rawAmount: rawAmount,
            balanceCents: balanceCents,
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second,
            transactionId: 200000 + tripId,
            amountCents: processType == 4 || processType == 6 ? -rawAmount : 0
        )
    }
}

nonisolated enum KrOneCardProtocol {
    static let configHeader: [UInt8] = [0x00, 0xA4, 0x04, 0x00]
    static let configPayload: [UInt8] = [0xA0, 0x00, 0x00, 0x04, 0x52, 0x00, 0x01]
    static let configLe = 256
    static let fallbackHeader: [UInt8] = [0x00, 0xA4, 0x04, 0x00]
    static let fallbackPayload: [UInt8] = [0xD4, 0x10, 0x00, 0x00, 0x03, 0x00, 0x01]
    static let fallbackLe = 256
    static let balanceHeader: [UInt8] = [0x90, 0x4C, 0x00, 0x00]
    static let balancePayload: [UInt8] = []
    static let balanceLe = 4
    static let efTransHeader: [UInt8] = [0x00, 0xA4, 0x00, 0x0C]
    static let efTransPayload: [UInt8] = [0x00, 0x03]
    static let efTransLe = 256
    static let readHeader: [UInt8] = [0x00, 0xB2, 0x01, 0x24]
    static let readPayload: [UInt8] = []
    static let readLe = 52

    struct BalanceFields {
        let balance: Int
    }

    static func balance(_ b: [UInt8]) -> BalanceFields? {
        guard b.count >= 4 else { return nil }
        let balance = (((Int(b[0]) * 256 + Int(b[1])) * 256 + Int(b[2])) * 256 + Int(b[3]))
        return BalanceFields(
            balance: balance
        )
    }

    struct HistoryFields {
        let processType: Int
        let balance: Int
        let transactionId: Int
        let amount: Int
        let year: Int
        let month: Int
        let day: Int
        let hour: Int
        let minute: Int
        let second: Int
    }

    static func history(_ b: [UInt8]) -> HistoryFields? {
        guard b.count >= 46 else { return nil }
        let processType = Int(b[0])
        let balance = (((Int(b[2]) * 256 + Int(b[3])) * 256 + Int(b[4])) * 256 + Int(b[5]))
        let transactionId = (((Int(b[6]) * 256 + Int(b[7])) * 256 + Int(b[8])) * 256 + Int(b[9]))
        let amount = (((Int(b[10]) * 256 + Int(b[11])) * 256 + Int(b[12])) * 256 + Int(b[13]))
        let yearPart0 = (Int(b[26]) / 16 * 10 + Int(b[26]) % 16)
        let yearPart1 = yearPart0 * 100 + (Int(b[27]) / 16 * 10 + Int(b[27]) % 16)
        let year = yearPart1
        let month = (Int(b[28]) / 16 * 10 + Int(b[28]) % 16)
        let day = (Int(b[29]) / 16 * 10 + Int(b[29]) % 16)
        let hour = (Int(b[30]) / 16 * 10 + Int(b[30]) % 16)
        let minute = (Int(b[31]) / 16 * 10 + Int(b[31]) % 16)
        let second = (Int(b[32]) / 16 * 10 + Int(b[32]) % 16)
        return HistoryFields(
            processType: processType,
            balance: balance,
            transactionId: transactionId,
            amount: amount,
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second
        )
    }
}

nonisolated enum TwICashProtocol {
    static let selectHeader: [UInt8] = [0x90, 0x5A, 0x00, 0x00]
    static let selectPayload: [UInt8] = [0x11, 0x87, 0x16]
    static let selectLe = 256
    static let numberHeader: [UInt8] = [0x90, 0xBD, 0x00, 0x00]
    static let numberPayload: [UInt8] = [0x03, 0x00, 0x00, 0x00, 0x08, 0x00, 0x00]
    static let numberLe = 256
    static let balanceHeader: [UInt8] = [0x90, 0x6C, 0x00, 0x00]
    static let balancePayload: [UInt8] = [0x06]
    static let balanceLe = 256
    static let recordsHeader: [UInt8] = [0x90, 0xBB, 0x00, 0x00]
    static let recordsPayload: [UInt8] = [0x0D, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00]
    static let recordsLe = 256
    static let moreHeader: [UInt8] = [0x90, 0xAF, 0x00, 0x00]
    static let morePayload: [UInt8] = []
    static let moreLe = 256

    struct BalanceFields {
        let balance: Int
    }

    static func balance(_ b: [UInt8]) -> BalanceFields? {
        guard b.count >= 4 else { return nil }
        let balanceBits = (((Int(b[3]) * 256 + Int(b[2])) * 256 + Int(b[1])) * 256 + Int(b[0]))
        let balance = balanceBits >= 2147483648 ? balanceBits - 4294967296 : balanceBits
        return BalanceFields(
            balance: balance
        )
    }

    struct HistoryFields {
        let year: Int
        let month: Int
        let day: Int
        let hour: Int
        let minute: Int
        let second: Int
        let mappingCode: Int
        let processType: Int
        let rawAmount: Int
        let amount: Int
    }

    static func history(_ b: [UInt8]) -> HistoryFields? {
        guard b.count >= 51 else { return nil }
        let yearPart0 = (Int(b[4]) / 16 * 10 + Int(b[4]) % 16)
        let yearPart1 = yearPart0 * 100 + (Int(b[5]) / 16 * 10 + Int(b[5]) % 16)
        let year = yearPart1
        let month = (Int(b[6]) / 16 * 10 + Int(b[6]) % 16)
        let day = (Int(b[7]) / 16 * 10 + Int(b[7]) % 16)
        let hour = (Int(b[8]) / 16 * 10 + Int(b[8]) % 16)
        let minute = (Int(b[9]) / 16 * 10 + Int(b[9]) % 16)
        let second = (Int(b[10]) / 16 * 10 + Int(b[10]) % 16)
        let mappingCode = ((Int(b[19]) * 256 + Int(b[20])) * 256 + Int(b[21]))
        let processType = Int(b[38])
        let rawAmountPart0 = (Int(b[43]) / 16 * 10 + Int(b[43]) % 16)
        let rawAmountPart1 = rawAmountPart0 * 100 + (Int(b[44]) / 16 * 10 + Int(b[44]) % 16)
        let rawAmountPart2 = rawAmountPart1 * 100 + (Int(b[45]) / 16 * 10 + Int(b[45]) % 16)
        let rawAmountPart3 = rawAmountPart2 * 100 + (Int(b[46]) / 16 * 10 + Int(b[46]) % 16)
        let rawAmount = rawAmountPart3
        return HistoryFields(
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second,
            mappingCode: mappingCode,
            processType: processType,
            rawAmount: rawAmount,
            amount: processType <= 21 || [72, 73, 81, 84].contains(processType) ? -rawAmount : rawAmount
        )
    }
}

nonisolated enum UsClipperProtocol {
    static let selectHeader: [UInt8] = [0x90, 0x5A, 0x00, 0x00]
    static let selectPayload: [UInt8] = [0x90, 0x11, 0xF2]
    static let selectLe = 256
    static let settingsHeader: [UInt8] = [0x90, 0xF5, 0x00, 0x00]
    static let settingsPayload: [UInt8] = [0x02]
    static let settingsLe = 256
    static let readDataHeader: [UInt8] = [0x90, 0xBD, 0x00, 0x00]
    static let readDataPayload: [UInt8] = [0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00]
    static let readDataLe = 256
    static let readRecordsHeader: [UInt8] = [0x90, 0xBB, 0x00, 0x00]
    static let readRecordsPayload: [UInt8] = [0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00]
    static let readRecordsLe = 256
    static let valueHeader: [UInt8] = [0x90, 0x6C, 0x00, 0x00]
    static let valuePayload: [UInt8] = [0x02]
    static let valueLe = 256
    static let moreHeader: [UInt8] = [0x90, 0xAF, 0x00, 0x00]
    static let morePayload: [UInt8] = []
    static let moreLe = 256
    static let balanceFile = 2
    static let chargeFile = 4
    static let tripFile = 14
    static let infoFile = 8
    static let identityFile = 1

    struct BalanceFields {
        let balanceCents: Int
    }

    static func balance(_ b: [UInt8]) -> BalanceFields? {
        guard b.count >= 20 else { return nil }
        let balanceCentsBits = (Int(b[18]) * 256 + Int(b[19]))
        let balanceCents = balanceCentsBits >= 32768 ? balanceCentsBits - 65536 : balanceCentsBits
        return BalanceFields(
            balanceCents: balanceCents
        )
    }

    struct ChargeFields {
        let agency: Int
        let timestamp: Int
        let amountCents: Int
    }

    static func charge(_ b: [UInt8]) -> ChargeFields? {
        guard b.count >= 32 else { return nil }
        let agency = (Int(b[2]) * 256 + Int(b[3]))
        let timestamp = (((Int(b[4]) * 256 + Int(b[5])) * 256 + Int(b[6])) * 256 + Int(b[7]))
        let amountCents = (Int(b[14]) * 256 + Int(b[15]))
        return ChargeFields(
            agency: agency,
            timestamp: timestamp,
            amountCents: amountCents
        )
    }

    struct TripFields {
        let agency: Int
        let fareCents: Int
        let entry: Int
        let exit: Int
        let stationIn: Int
        let stationOut: Int
        let route: Int
        let transport: Int
        let amountCents: Int
    }

    static func trip(_ b: [UInt8]) -> TripFields? {
        guard b.count >= 32 else { return nil }
        let agency = (Int(b[2]) * 256 + Int(b[3]))
        let fareCents = (Int(b[6]) * 256 + Int(b[7]))
        let entry = (((Int(b[12]) * 256 + Int(b[13])) * 256 + Int(b[14])) * 256 + Int(b[15]))
        let exit = (((Int(b[16]) * 256 + Int(b[17])) * 256 + Int(b[18])) * 256 + Int(b[19]))
        let stationIn = (Int(b[20]) * 256 + Int(b[21]))
        let stationOut = (Int(b[22]) * 256 + Int(b[23]))
        let route = (Int(b[28]) * 256 + Int(b[29]))
        let transport = (Int(b[30]) * 256 + Int(b[31]))
        return TripFields(
            agency: agency,
            fareCents: fareCents,
            entry: entry,
            exit: exit,
            stationIn: stationIn,
            stationOut: stationOut,
            route: route,
            transport: transport,
            amountCents: -fareCents
        )
    }
}

nonisolated enum SpEZLinkProtocol {
    static let selectHeader: [UInt8] = [0x00, 0xA4, 0x00, 0x00]
    static let selectPayload: [UInt8] = [0x40, 0x00]
    static let selectLe = 256
    static let purseHeader: [UInt8] = [0x90, 0x32, 0x03, 0x00]
    static let pursePayload: [UInt8] = []
    static let purseLe = 256
    static let historyHeader: [UInt8] = [0x90, 0x32, 0x03, 0x00]
    static let historyPayload: [UInt8] = [0x00]
    static let historyLe = 256
    static let retryHeader: [UInt8] = [0x90, 0x32, 0x03, 0x00]
    static let retryPayload: [UInt8] = []
    static let retryLe = 80

    struct BalanceFields {
        let balanceCents: Int
        let count: Int
    }

    static func balance(_ b: [UInt8]) -> BalanceFields? {
        guard b.count >= 62 else { return nil }
        let balanceCentsBits = ((Int(b[2]) * 256 + Int(b[3])) * 256 + Int(b[4]))
        let balanceCents = balanceCentsBits >= 8388608 ? balanceCentsBits - 16777216 : balanceCentsBits
        let count = Int(b[40])
        return BalanceFields(
            balanceCents: balanceCents,
            count: count
        )
    }

    struct HistoryFields {
        let processType: Int
        let amountCents: Int
        let seconds: Int
    }

    static func history(_ b: [UInt8]) -> HistoryFields? {
        guard b.count >= 16 else { return nil }
        let processType = Int(b[0])
        let amountCentsBits = ((Int(b[1]) * 256 + Int(b[2])) * 256 + Int(b[3]))
        let amountCents = amountCentsBits >= 8388608 ? amountCentsBits - 16777216 : amountCentsBits
        let seconds = (((Int(b[4]) * 256 + Int(b[5])) * 256 + Int(b[6])) * 256 + Int(b[7]))
        return HistoryFields(
            processType: processType,
            amountCents: amountCents,
            seconds: seconds
        )
    }
}
