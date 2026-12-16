import { CurrencyType } from '../CardInfo'

export function money(value: number, currency: CurrencyType): string {
  const fraction = currency === CurrencyType.jpy || currency === CurrencyType.krw ||
    currency === CurrencyType.idr || currency === CurrencyType.ntd ? 0 : 2
  const digits = Math.abs(value).toFixed(fraction).replace(/\B(?=(\d{3})+(?!\d))/g, ',')
  const sign = value < 0 ? '-' : ''
  switch (currency) {
    case CurrencyType.jpy: return sign + digits + '円'
    case CurrencyType.hkd: return sign + 'HK$' + digits
    case CurrencyType.rmb: return sign + 'CN¥' + digits
    case CurrencyType.ntd: return sign + 'NT$' + digits
    case CurrencyType.krw: return sign + '₩' + digits
    case CurrencyType.idr: return sign + 'Rp' + digits
    case CurrencyType.sgd: return sign + 'S$' + digits
    case CurrencyType.usd: return sign + '$' + digits
  }
}

export function cardType(type: string, fallback: string): string {
  switch (type) {
    case 'card.suica': return 'Suica'
    case 'card.tmoney': return 'T-money'
    case 'card.DoCard': return 'DoCard'
    default: return type.startsWith('card.') || type.trim() === '' ? fallback : type
  }
}

export function historyDate(date: Date): string {
  return date.getFullYear() + '/' + (date.getMonth() + 1) + '/' + date.getDate()
}
