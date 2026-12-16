export const sampleDay1 = new Date(2025, 11, 29, 10, 32)
export const sampleDay2 = new Date(2025, 11, 29, 19, 21)
export const sampleDay3 = new Date(2026, 0, 3, 12, 58)

export interface ResultHistory {
  processType?: number
  processType4?: number
  date: Date
  balance: number
  amount: number | null
  lineIn: number
  stationIn: number
  lineOut: number
  stationOut: number
  transactionId: number
  mappingID?: string
  responseOrder?: number
}

export interface ResultSample {
  balance: number
  idm: string
  type: string
  history: ResultHistory[]
}

export function sortedHistory(rows: ResultHistory[]): ResultHistory[] {
  return rows.slice().sort((a: ResultHistory, b: ResultHistory) =>
    b.transactionId - a.transactionId || b.date.getTime() - a.date.getTime() ||
    (a.responseOrder ?? 0) - (b.responseOrder ?? 0))
}

export function balanceChange(rows: ResultHistory[], index: number): number | null {
  const row = rows[index]
  const previous = rows[index + 1]
  if (previous) {
    return Math.round((row.balance - previous.balance) * 100) / 100
  }
  return row.processType === 0x19 ? row.balance : row.amount
}
