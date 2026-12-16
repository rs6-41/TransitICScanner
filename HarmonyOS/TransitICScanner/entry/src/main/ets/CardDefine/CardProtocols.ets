export class TransitAPDU {
    static encode(header: number[], payload: number[], le: number): Uint8Array | null {
        if (header.length !== 4 || payload.length > 255 || !Number.isInteger(le) || le < 1 || le > 256) {
            return null
        }
        if (header.concat(payload).some((n: number) => !Number.isInteger(n) || n < 0 || n > 255)) {
            return null
        }
        const size: number[] = payload.length === 0 ? [] : [payload.length]
        return new Uint8Array(header.concat(size, payload, [le % 256]))
    }
}

export class JpICProtocol {
    static get balanceService(): number[] { return [0x8B, 0x00] }
    static readonly balanceStart: number = 0
    static readonly balanceCount: number = 1
    static readonly balanceBatch: number = 1
    static get historyService(): number[] { return [0x0F, 0x09] }
    static readonly historyStart: number = 0
    static readonly historyCount: number = 20
    static readonly historyBatch: number = 10
    static balanceBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpICProtocol.balanceCount)
        for (let i = 0; i < count; i++) {
            if (i % JpICProtocol.balanceBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpICProtocol.balanceStart + i]))
        }
        return chunks
    }
    static historyBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpICProtocol.historyCount)
        for (let i = 0; i < count; i++) {
            if (i % JpICProtocol.historyBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpICProtocol.historyStart + i]))
        }
        return chunks
    }

    static balance(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const balance = (b[12] * 256 + b[11])
        result.set("balance", balance)
        return result
    }

    static history(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const processType = b[1]
        result.set("processType", processType)
        const packedDate = (b[4] * 256 + b[5])
        result.set("packedDate", packedDate)
        const lineIn = b[6]
        result.set("lineIn", lineIn)
        const stationIn = b[7]
        result.set("stationIn", stationIn)
        const lineOut = b[8]
        result.set("lineOut", lineOut)
        const stationOut = b[9]
        result.set("stationOut", stationOut)
        const balance = (b[11] * 256 + b[10])
        result.set("balance", balance)
        const transactionId = (b[13] * 256 + b[14])
        result.set("transactionId", transactionId)
        result.set("year", 2000 + (packedDate >> 9))
        result.set("month", (packedDate >> 5) & 15)
        result.set("day", packedDate & 31)
        return result
    }
}

export class JpNplusProtocol {
    static get balanceService(): number[] { return [0x8B, 0x40] }
    static readonly balanceStart: number = 1
    static readonly balanceCount: number = 1
    static readonly balanceBatch: number = 1
    static get historyService(): number[] { return [0xCF, 0x80] }
    static readonly historyStart: number = 0
    static readonly historyCount: number = 20
    static readonly historyBatch: number = 10
    static balanceBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpNplusProtocol.balanceCount)
        for (let i = 0; i < count; i++) {
            if (i % JpNplusProtocol.balanceBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpNplusProtocol.balanceStart + i]))
        }
        return chunks
    }
    static historyBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpNplusProtocol.historyCount)
        for (let i = 0; i < count; i++) {
            if (i % JpNplusProtocol.historyBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpNplusProtocol.historyStart + i]))
        }
        return chunks
    }

    static balance(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const balance = (b[6] * 256 + b[5])
        result.set("balance", balance)
        return result
    }

    static history(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const packedDate = (b[0] * 256 + b[1])
        result.set("packedDate", packedDate)
        const hour = b[2]
        result.set("hour", hour)
        const minute = b[3]
        result.set("minute", minute)
        const second = b[4]
        result.set("second", second)
        const processType = b[13]
        result.set("processType", processType)
        const balance = (b[14] * 256 + b[15])
        result.set("balance", balance)
        result.set("year", 2000 + (packedDate >> 9))
        result.set("month", (packedDate >> 5) & 15)
        result.set("day", packedDate & 31)
        return result
    }
}

export class JpOKICAProtocol {
    static get historyService(): number[] { return [0x8F, 0x02] }
    static readonly historyStart: number = 0
    static readonly historyCount: number = 20
    static readonly historyBatch: number = 10
    static historyBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpOKICAProtocol.historyCount)
        for (let i = 0; i < count; i++) {
            if (i % JpOKICAProtocol.historyBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpOKICAProtocol.historyStart + i]))
        }
        return chunks
    }

    static history(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const processType4 = (((b[0] * 256 + b[1]) * 256 + b[2]) * 256 + b[3])
        result.set("processType4", processType4)
        const processType = b[1]
        result.set("processType", processType)
        const packedDate = (b[4] * 256 + b[5])
        result.set("packedDate", packedDate)
        const lineIn = b[6]
        result.set("lineIn", lineIn)
        const stationIn = b[7]
        result.set("stationIn", stationIn)
        const lineOut = b[8]
        result.set("lineOut", lineOut)
        const stationOut = b[9]
        result.set("stationOut", stationOut)
        const balance = (b[11] * 256 + b[10])
        result.set("balance", balance)
        const transactionId = (b[13] * 256 + b[14])
        result.set("transactionId", transactionId)
        result.set("year", 2000 + (packedDate >> 9))
        result.set("month", (packedDate >> 5) & 15)
        result.set("day", packedDate & 31)
        return result
    }
}

export class JpDoCardProtocol {
    static get historyService(): number[] { return [0x0F, 0x01] }
    static readonly historyStart: number = 0
    static readonly historyCount: number = 20
    static readonly historyBatch: number = 1
    static get issueService(): number[] { return [0x4B, 0x00] }
    static readonly issueStart: number = 0
    static readonly issueCount: number = 1
    static readonly issueBatch: number = 1
    static historyBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpDoCardProtocol.historyCount)
        for (let i = 0; i < count; i++) {
            if (i % JpDoCardProtocol.historyBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpDoCardProtocol.historyStart + i]))
        }
        return chunks
    }
    static issueBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpDoCardProtocol.issueCount)
        for (let i = 0; i < count; i++) {
            if (i % JpDoCardProtocol.issueBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpDoCardProtocol.issueStart + i]))
        }
        return chunks
    }

    static balance(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const balance = (b[14] * 256 + b[15])
        result.set("balance", balance)
        return result
    }

    static history(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const month = b[0]
        result.set("month", month)
        const day = b[1]
        result.set("day", day)
        const lineIn = b[2]
        result.set("lineIn", lineIn)
        const stationIn = b[3]
        result.set("stationIn", stationIn)
        const dateRaw = (b[4] * 256 + b[5])
        result.set("dateRaw", dateRaw)
        const lineOut = b[6]
        result.set("lineOut", lineOut)
        const stationOut = b[7]
        result.set("stationOut", stationOut)
        const transactionId = b[11]
        result.set("transactionId", transactionId)
        const processType = b[12]
        result.set("processType", processType)
        const balance = (b[14] * 256 + b[15])
        result.set("balance", balance)
        return result
    }
}

export class JpRapicaProtocol {
    static get issueService(): number[] { return [0x0B, 0x00] }
    static readonly issueStart: number = 0
    static readonly issueCount: number = 1
    static readonly issueBatch: number = 1
    static get attributeService(): number[] { return [0x4B, 0x00] }
    static readonly attributeStart: number = 0
    static readonly attributeCount: number = 2
    static readonly attributeBatch: number = 2
    static get historyService(): number[] { return [0x8F, 0x00] }
    static readonly historyStart: number = 0
    static readonly historyCount: number = 16
    static readonly historyBatch: number = 8
    static issueBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpRapicaProtocol.issueCount)
        for (let i = 0; i < count; i++) {
            if (i % JpRapicaProtocol.issueBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpRapicaProtocol.issueStart + i]))
        }
        return chunks
    }
    static attributeBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpRapicaProtocol.attributeCount)
        for (let i = 0; i < count; i++) {
            if (i % JpRapicaProtocol.attributeBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpRapicaProtocol.attributeStart + i]))
        }
        return chunks
    }
    static historyBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), JpRapicaProtocol.historyCount)
        for (let i = 0; i < count; i++) {
            if (i % JpRapicaProtocol.historyBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, JpRapicaProtocol.historyStart + i]))
        }
        return chunks
    }

    static attribute(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const balance = (b[4] * 256 + b[5])
        result.set("balance", balance)
        const premium = (b[6] * 256 + b[7])
        result.set("premium", premium)
        return result
    }

    static history(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const stamp = ((b[0] * 256 + b[1]) * 256 + b[2])
        result.set("stamp", stamp)
        const processType4 = (((b[3] * 256 + b[4]) * 256 + b[5]) * 256 + b[6])
        result.set("processType4", processType4)
        const processType = b[12]
        result.set("processType", processType)
        const balance = (b[14] * 256 + b[15])
        result.set("balance", balance)
        const md = stamp >> 12
        const hm = stamp & 4095
        result.set("month", Math.floor(md / 100))
        result.set("hour", Math.floor(hm / 100))
        result.set("day", md % 100)
        result.set("minute", hm % 100)
        return result
    }
}

export class HkOctopusProtocol {
    static get balanceService(): number[] { return [0x17, 0x01] }
    static readonly balanceStart: number = 0
    static readonly balanceCount: number = 1
    static readonly balanceBatch: number = 1
    static balanceBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), HkOctopusProtocol.balanceCount)
        for (let i = 0; i < count; i++) {
            if (i % HkOctopusProtocol.balanceBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, HkOctopusProtocol.balanceStart + i]))
        }
        return chunks
    }

    static balance(b: Uint8Array): Map<string, number> | null {
        if (b.length < 4) { return null }
        const result = new Map<string, number>()
        const raw = (((b[0] * 256 + b[1]) * 256 + b[2]) * 256 + b[3])
        result.set("raw", raw)
        result.set("balanceTenths", raw >= 500 ? raw - 500 : 0)
        return result
    }
}

export class IdKAIProtocol {
    static get identityService(): number[] { return [0x0B, 0x30] }
    static readonly identityStart: number = 0
    static readonly identityCount: number = 1
    static readonly identityBatch: number = 1
    static get balanceService(): number[] { return [0x17, 0x10] }
    static readonly balanceStart: number = 0
    static readonly balanceCount: number = 1
    static readonly balanceBatch: number = 1
    static get historyService(): number[] { return [0x0F, 0x20] }
    static readonly historyStart: number = 0
    static readonly historyCount: number = 20
    static readonly historyBatch: number = 1
    static identityBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), IdKAIProtocol.identityCount)
        for (let i = 0; i < count; i++) {
            if (i % IdKAIProtocol.identityBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, IdKAIProtocol.identityStart + i]))
        }
        return chunks
    }
    static balanceBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), IdKAIProtocol.balanceCount)
        for (let i = 0; i < count; i++) {
            if (i % IdKAIProtocol.balanceBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, IdKAIProtocol.balanceStart + i]))
        }
        return chunks
    }
    static historyBlocks(limit: number): Uint8Array[][] {
        const chunks: Uint8Array[][] = []
        const count = Math.min(Math.floor(limit), IdKAIProtocol.historyCount)
        for (let i = 0; i < count; i++) {
            if (i % IdKAIProtocol.historyBatch === 0) { chunks.push([]) }
            chunks[chunks.length - 1].push(new Uint8Array([128, IdKAIProtocol.historyStart + i]))
        }
        return chunks
    }

    static balance(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const balance = (((b[3] * 256 + b[2]) * 256 + b[1]) * 256 + b[0])
        result.set("balance", balance)
        const lastAmount = (((b[7] * 256 + b[6]) * 256 + b[5]) * 256 + b[4])
        result.set("lastAmount", lastAmount)
        const counter = ((b[13] * 256 + b[14]) * 256 + b[15])
        result.set("counter", counter)
        return result
    }

    static history(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const timestamp = (((b[0] * 256 + b[1]) * 256 + b[2]) * 256 + b[3])
        result.set("timestamp", timestamp)
        const rawAmount = (((b[4] * 256 + b[5]) * 256 + b[6]) * 256 + b[7])
        result.set("rawAmount", rawAmount)
        const gate = (b[8] * 256 + b[9])
        result.set("gate", gate)
        const processType = b[12]
        result.set("processType", processType)
        const transactionId = ((b[13] * 256 + b[14]) * 256 + b[15])
        result.set("transactionId", transactionId)
        result.set("amount", processType == 1 ? rawAmount : -rawAmount)
        return result
    }
}

export class CnTunionProtocol {
    static get balanceHeader(): number[] { return [0x80, 0x5C, 0x00, 0x02] }
    static get balancePayload(): number[] { return [] }
    static readonly balanceLe: number = 4
    static get selectHeader(): number[] { return [0x00, 0xA4, 0x04, 0x00] }
    static get selectPayload(): number[] { return [0xA0, 0x00, 0x00, 0x06, 0x32, 0x01, 0x01, 0x05] }
    static readonly selectLe: number = 256
    static get alternateHeader(): number[] { return [0x00, 0xA4, 0x04, 0x00] }
    static get alternatePayload(): number[] { return [0xA0, 0x00, 0x00, 0x06, 0x32, 0x01, 0x01, 0x06] }
    static readonly alternateLe: number = 256
    static get directoryHeader(): number[] { return [0x00, 0xA4, 0x04, 0x00] }
    static get directoryPayload(): number[] { return [0x32, 0x50, 0x41, 0x59, 0x2E, 0x53, 0x59, 0x53, 0x2E, 0x44, 0x44, 0x46, 0x30, 0x31] }
    static readonly directoryLe: number = 256
    static get managementHeader(): number[] { return [0x00, 0xB0, 0x97, 0x00] }
    static get managementPayload(): number[] { return [] }
    static readonly managementLe: number = 60
    static get transactionHeader(): number[] { return [0x00, 0xB2, 0x01, 0xC4] }
    static get transactionPayload(): number[] { return [] }
    static readonly transactionLe: number = 256
    static get tripHeader(): number[] { return [0x00, 0xB2, 0x01, 0xF4] }
    static get tripPayload(): number[] { return [] }
    static readonly tripLe: number = 256

    static transaction(b: Uint8Array): Map<string, number> | null {
        if (b.length < 23) { return null }
        const result = new Map<string, number>()
        const sequence = (b[0] * 256 + b[1])
        result.set("sequence", sequence)
        const rawAmount = (((b[5] * 256 + b[6]) * 256 + b[7]) * 256 + b[8])
        result.set("rawAmount", rawAmount)
        const processType = b[9]
        result.set("processType", processType)
        const year = ((Math.floor(b[16] / 16) * 10 + b[16] % 16) * 100 + (Math.floor(b[17] / 16) * 10 + b[17] % 16))
        result.set("year", year)
        const month = (Math.floor(b[18] / 16) * 10 + b[18] % 16)
        result.set("month", month)
        const day = (Math.floor(b[19] / 16) * 10 + b[19] % 16)
        result.set("day", day)
        const hour = (Math.floor(b[20] / 16) * 10 + b[20] % 16)
        result.set("hour", hour)
        const minute = (Math.floor(b[21] / 16) * 10 + b[21] % 16)
        result.set("minute", minute)
        const second = (Math.floor(b[22] / 16) * 10 + b[22] % 16)
        result.set("second", second)
        result.set("transactionId", 100000 + sequence)
        result.set("amountCents", processType == 6 || processType == 9 ? -rawAmount : (processType == 1 || processType == 2 ? rawAmount : 0))
        return result
    }

    static trip(b: Uint8Array): Map<string, number> | null {
        if (b.length < 48) { return null }
        const result = new Map<string, number>()
        const processType = b[0]
        result.set("processType", processType)
        const tripId = (b[1] * 256 + b[2])
        result.set("tripId", tripId)
        const rawAmount = (((b[17] * 256 + b[18]) * 256 + b[19]) * 256 + b[20])
        result.set("rawAmount", rawAmount)
        const balanceCentsBits = (((b[21] * 256 + b[22]) * 256 + b[23]) * 256 + b[24])
        const balanceCents = balanceCentsBits >= 2147483648 ? balanceCentsBits - 4294967296 : balanceCentsBits
        result.set("balanceCents", balanceCents)
        const year = ((Math.floor(b[25] / 16) * 10 + b[25] % 16) * 100 + (Math.floor(b[26] / 16) * 10 + b[26] % 16))
        result.set("year", year)
        const month = (Math.floor(b[27] / 16) * 10 + b[27] % 16)
        result.set("month", month)
        const day = (Math.floor(b[28] / 16) * 10 + b[28] % 16)
        result.set("day", day)
        const hour = (Math.floor(b[29] / 16) * 10 + b[29] % 16)
        result.set("hour", hour)
        const minute = (Math.floor(b[30] / 16) * 10 + b[30] % 16)
        result.set("minute", minute)
        const second = (Math.floor(b[31] / 16) * 10 + b[31] % 16)
        result.set("second", second)
        result.set("transactionId", 200000 + tripId)
        result.set("amountCents", processType == 4 || processType == 6 ? -rawAmount : 0)
        return result
    }
}

export class KrOneCardProtocol {
    static get configHeader(): number[] { return [0x00, 0xA4, 0x04, 0x00] }
    static get configPayload(): number[] { return [0xA0, 0x00, 0x00, 0x04, 0x52, 0x00, 0x01] }
    static readonly configLe: number = 256
    static get fallbackHeader(): number[] { return [0x00, 0xA4, 0x04, 0x00] }
    static get fallbackPayload(): number[] { return [0xD4, 0x10, 0x00, 0x00, 0x03, 0x00, 0x01] }
    static readonly fallbackLe: number = 256
    static get balanceHeader(): number[] { return [0x90, 0x4C, 0x00, 0x00] }
    static get balancePayload(): number[] { return [] }
    static readonly balanceLe: number = 4
    static get efTransHeader(): number[] { return [0x00, 0xA4, 0x00, 0x0C] }
    static get efTransPayload(): number[] { return [0x00, 0x03] }
    static readonly efTransLe: number = 256
    static get readHeader(): number[] { return [0x00, 0xB2, 0x01, 0x24] }
    static get readPayload(): number[] { return [] }
    static readonly readLe: number = 52

    static balance(b: Uint8Array): Map<string, number> | null {
        if (b.length < 4) { return null }
        const result = new Map<string, number>()
        const balance = (((b[0] * 256 + b[1]) * 256 + b[2]) * 256 + b[3])
        result.set("balance", balance)
        return result
    }

    static history(b: Uint8Array): Map<string, number> | null {
        if (b.length < 46) { return null }
        const result = new Map<string, number>()
        const processType = b[0]
        result.set("processType", processType)
        const balance = (((b[2] * 256 + b[3]) * 256 + b[4]) * 256 + b[5])
        result.set("balance", balance)
        const transactionId = (((b[6] * 256 + b[7]) * 256 + b[8]) * 256 + b[9])
        result.set("transactionId", transactionId)
        const amount = (((b[10] * 256 + b[11]) * 256 + b[12]) * 256 + b[13])
        result.set("amount", amount)
        const year = ((Math.floor(b[26] / 16) * 10 + b[26] % 16) * 100 + (Math.floor(b[27] / 16) * 10 + b[27] % 16))
        result.set("year", year)
        const month = (Math.floor(b[28] / 16) * 10 + b[28] % 16)
        result.set("month", month)
        const day = (Math.floor(b[29] / 16) * 10 + b[29] % 16)
        result.set("day", day)
        const hour = (Math.floor(b[30] / 16) * 10 + b[30] % 16)
        result.set("hour", hour)
        const minute = (Math.floor(b[31] / 16) * 10 + b[31] % 16)
        result.set("minute", minute)
        const second = (Math.floor(b[32] / 16) * 10 + b[32] % 16)
        result.set("second", second)
        return result
    }
}

export class TwICashProtocol {
    static get selectHeader(): number[] { return [0x90, 0x5A, 0x00, 0x00] }
    static get selectPayload(): number[] { return [0x11, 0x87, 0x16] }
    static readonly selectLe: number = 256
    static get numberHeader(): number[] { return [0x90, 0xBD, 0x00, 0x00] }
    static get numberPayload(): number[] { return [0x03, 0x00, 0x00, 0x00, 0x08, 0x00, 0x00] }
    static readonly numberLe: number = 256
    static get balanceHeader(): number[] { return [0x90, 0x6C, 0x00, 0x00] }
    static get balancePayload(): number[] { return [0x06] }
    static readonly balanceLe: number = 256
    static get recordsHeader(): number[] { return [0x90, 0xBB, 0x00, 0x00] }
    static get recordsPayload(): number[] { return [0x0D, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00] }
    static readonly recordsLe: number = 256
    static get moreHeader(): number[] { return [0x90, 0xAF, 0x00, 0x00] }
    static get morePayload(): number[] { return [] }
    static readonly moreLe: number = 256

    static balance(b: Uint8Array): Map<string, number> | null {
        if (b.length < 4) { return null }
        const result = new Map<string, number>()
        const balanceBits = (((b[3] * 256 + b[2]) * 256 + b[1]) * 256 + b[0])
        const balance = balanceBits >= 2147483648 ? balanceBits - 4294967296 : balanceBits
        result.set("balance", balance)
        return result
    }

    static history(b: Uint8Array): Map<string, number> | null {
        if (b.length < 51) { return null }
        const result = new Map<string, number>()
        const year = ((Math.floor(b[4] / 16) * 10 + b[4] % 16) * 100 + (Math.floor(b[5] / 16) * 10 + b[5] % 16))
        result.set("year", year)
        const month = (Math.floor(b[6] / 16) * 10 + b[6] % 16)
        result.set("month", month)
        const day = (Math.floor(b[7] / 16) * 10 + b[7] % 16)
        result.set("day", day)
        const hour = (Math.floor(b[8] / 16) * 10 + b[8] % 16)
        result.set("hour", hour)
        const minute = (Math.floor(b[9] / 16) * 10 + b[9] % 16)
        result.set("minute", minute)
        const second = (Math.floor(b[10] / 16) * 10 + b[10] % 16)
        result.set("second", second)
        const mappingCode = ((b[19] * 256 + b[20]) * 256 + b[21])
        result.set("mappingCode", mappingCode)
        const processType = b[38]
        result.set("processType", processType)
        const rawAmount = ((((Math.floor(b[43] / 16) * 10 + b[43] % 16) * 100 + (Math.floor(b[44] / 16) * 10 + b[44] % 16)) * 100 + (Math.floor(b[45] / 16) * 10 + b[45] % 16)) * 100 + (Math.floor(b[46] / 16) * 10 + b[46] % 16))
        result.set("rawAmount", rawAmount)
        result.set("amount", processType <= 21 || processType == 72 || processType == 73 || processType == 81 || processType == 84 ? -rawAmount : rawAmount)
        return result
    }
}

export class UsClipperProtocol {
    static get selectHeader(): number[] { return [0x90, 0x5A, 0x00, 0x00] }
    static get selectPayload(): number[] { return [0x90, 0x11, 0xF2] }
    static readonly selectLe: number = 256
    static get settingsHeader(): number[] { return [0x90, 0xF5, 0x00, 0x00] }
    static get settingsPayload(): number[] { return [0x02] }
    static readonly settingsLe: number = 256
    static get readDataHeader(): number[] { return [0x90, 0xBD, 0x00, 0x00] }
    static get readDataPayload(): number[] { return [0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00] }
    static readonly readDataLe: number = 256
    static get readRecordsHeader(): number[] { return [0x90, 0xBB, 0x00, 0x00] }
    static get readRecordsPayload(): number[] { return [0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00] }
    static readonly readRecordsLe: number = 256
    static get valueHeader(): number[] { return [0x90, 0x6C, 0x00, 0x00] }
    static get valuePayload(): number[] { return [0x02] }
    static readonly valueLe: number = 256
    static get moreHeader(): number[] { return [0x90, 0xAF, 0x00, 0x00] }
    static get morePayload(): number[] { return [] }
    static readonly moreLe: number = 256
    static readonly balanceFile: number = 2
    static readonly chargeFile: number = 4
    static readonly tripFile: number = 14
    static readonly infoFile: number = 8
    static readonly identityFile: number = 1

    static balance(b: Uint8Array): Map<string, number> | null {
        if (b.length < 20) { return null }
        const result = new Map<string, number>()
        const balanceCentsBits = (b[18] * 256 + b[19])
        const balanceCents = balanceCentsBits >= 32768 ? balanceCentsBits - 65536 : balanceCentsBits
        result.set("balanceCents", balanceCents)
        return result
    }

    static charge(b: Uint8Array): Map<string, number> | null {
        if (b.length < 32) { return null }
        const result = new Map<string, number>()
        const agency = (b[2] * 256 + b[3])
        result.set("agency", agency)
        const timestamp = (((b[4] * 256 + b[5]) * 256 + b[6]) * 256 + b[7])
        result.set("timestamp", timestamp)
        const amountCents = (b[14] * 256 + b[15])
        result.set("amountCents", amountCents)
        return result
    }

    static trip(b: Uint8Array): Map<string, number> | null {
        if (b.length < 32) { return null }
        const result = new Map<string, number>()
        const agency = (b[2] * 256 + b[3])
        result.set("agency", agency)
        const fareCents = (b[6] * 256 + b[7])
        result.set("fareCents", fareCents)
        const entry = (((b[12] * 256 + b[13]) * 256 + b[14]) * 256 + b[15])
        result.set("entry", entry)
        const exit = (((b[16] * 256 + b[17]) * 256 + b[18]) * 256 + b[19])
        result.set("exit", exit)
        const stationIn = (b[20] * 256 + b[21])
        result.set("stationIn", stationIn)
        const stationOut = (b[22] * 256 + b[23])
        result.set("stationOut", stationOut)
        const route = (b[28] * 256 + b[29])
        result.set("route", route)
        const transport = (b[30] * 256 + b[31])
        result.set("transport", transport)
        result.set("amountCents", -fareCents)
        return result
    }
}

export class SpEZLinkProtocol {
    static get selectHeader(): number[] { return [0x00, 0xA4, 0x00, 0x00] }
    static get selectPayload(): number[] { return [0x40, 0x00] }
    static readonly selectLe: number = 256
    static get purseHeader(): number[] { return [0x90, 0x32, 0x03, 0x00] }
    static get pursePayload(): number[] { return [] }
    static readonly purseLe: number = 256
    static get historyHeader(): number[] { return [0x90, 0x32, 0x03, 0x00] }
    static get historyPayload(): number[] { return [0x00] }
    static readonly historyLe: number = 256
    static get retryHeader(): number[] { return [0x90, 0x32, 0x03, 0x00] }
    static get retryPayload(): number[] { return [] }
    static readonly retryLe: number = 80

    static balance(b: Uint8Array): Map<string, number> | null {
        if (b.length < 62) { return null }
        const result = new Map<string, number>()
        const balanceCentsBits = ((b[2] * 256 + b[3]) * 256 + b[4])
        const balanceCents = balanceCentsBits >= 8388608 ? balanceCentsBits - 16777216 : balanceCentsBits
        result.set("balanceCents", balanceCents)
        const count = b[40]
        result.set("count", count)
        return result
    }

    static history(b: Uint8Array): Map<string, number> | null {
        if (b.length < 16) { return null }
        const result = new Map<string, number>()
        const processType = b[0]
        result.set("processType", processType)
        const amountCentsBits = ((b[1] * 256 + b[2]) * 256 + b[3])
        const amountCents = amountCentsBits >= 8388608 ? amountCentsBits - 16777216 : amountCentsBits
        result.set("amountCents", amountCents)
        const seconds = (((b[4] * 256 + b[5]) * 256 + b[6]) * 256 + b[7])
        result.set("seconds", seconds)
        return result
    }
}
