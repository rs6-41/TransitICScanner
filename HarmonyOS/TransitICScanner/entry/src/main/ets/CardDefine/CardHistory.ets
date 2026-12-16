import { CardID } from '../CardInfo'
import { ResultHistory } from '../Result/ResultSample'
import { JpICProtocol, JpOKICAProtocol, KrOneCardProtocol } from './CardProtocols'

export function decodeCardHistory(id: CardID, record: Uint8Array): ResultHistory | null {
  let fields: Map<string, number> | null = null
  switch (id) {
    case CardID.jpIC:
    case CardID.jpIC_SAPICA:
    case CardID.jpIC_icsca:
    case CardID.jpIC_IruCa:
      if (record.length === 16) fields = JpICProtocol.history(record)
      break
    case CardID.jpOKICA:
      if (record.length === 16) fields = JpOKICAProtocol.history(record)
      break
    case CardID.krOneCard:
      fields = KrOneCardProtocol.history(record)
      break
    default:
      return null
  }
  if (!fields) return null
  const year = fields.get('year')!
  const month = fields.get('month')! - 1
  const day = fields.get('day')!
  const hour = fields.get('hour') ?? 0
  const minute = fields.get('minute') ?? 0
  const second = fields.get('second') ?? 0
  const date = new Date(year, month, day, hour, minute, second)
  if (date.getFullYear() !== year || date.getMonth() !== month || date.getDate() !== day ||
    date.getHours() !== hour || date.getMinutes() !== minute || date.getSeconds() !== second) {
    return null
  }
  return {
    processType: fields.get('processType'),
    processType4: fields.get('processType4'),
    date: date,
    balance: fields.get('balance')!,
    amount: fields.get('amount') ?? null,
    lineIn: fields.get('lineIn') ?? 0,
    stationIn: fields.get('stationIn') ?? 0,
    lineOut: fields.get('lineOut') ?? 0,
    stationOut: fields.get('stationOut') ?? 0,
    transactionId: fields.get('transactionId')!
  }
}
