import { ResultSample } from './Result/ResultSample'
import { RegionType } from './CardDefine/Area'

export enum AreaType {
  jp = 'jp',
  cn = 'cn',
  hk = 'hk',
  tw = 'tw',
  kr = 'kr',
  us = 'us',
  id = 'id',
  sg = 'sg'
}

export enum CardID {
  jpIC = 'jpIC',
  cnTunion = 'cnTunion',
  hkOctopus = 'hkOctopus',
  twICash = 'twICash',
  krOneCard = 'krOneCard',
  jpIC_icsca = 'jpIC_icsca',
  jpDoCard = 'jpDoCard',
  jpOKICA = 'jpOKICA',
  jpIC_SAPICA = 'jpIC_SAPICA',
  jpIC_IruCa = 'jpIC_IruCa',
  jpRapica = 'jpRapica',
  jpNplus = 'jpNplus',
  usClipper = 'usClipper',
  idKAI = 'idKAI',
  spEZLink = 'spEZLink'
}

export enum ScanType {
  nfc = 'nfc'
}

export enum PollingOption {
  iso18092 = 'iso18092',
  iso14443 = 'iso14443'
}

export enum CurrencyType {
  jpy = 'jpy',
  rmb = 'rmb',
  hkd = 'hkd',
  ntd = 'ntd',
  krw = 'krw',
  usd = 'usd',
  idr = 'idr',
  sgd = 'sgd'
}

export enum ConverterType {
  jpIC = 'jpIC',
  cnTunion = 'cnTunion',
  hkOctopus = 'hkOctopus',
  twICash = 'twICash',
  krOneCard = 'krOneCard',
  jpDoCard = 'jpDoCard',
  jpOKICA = 'jpOKICA',
  jpRapica = 'jpRapica',
  jpNplus = 'jpNplus',
  usClipper = 'usClipper',
  idKAI = 'idKAI',
  spEZLink = 'spEZLink'
}

export interface ScanOption {
  id: CardID
  nameShort: string
  scanType: ScanType
  pollingOption: PollingOption[]
  felicaSystemCodes: string[] | null
  url?: string
  historyCount: number
  currencyType: CurrencyType
  converter: ConverterType
  scrapingView?: (() => void) | null
}

export interface CardInfo {
  logo: string
  name: string
  title: Resource
  sortName: string
  area: AreaType
  countryCode: string[]
  prefectures: string[] | null
  regionOption: RegionType | null
  description: string | null
  scannedDescription: string
  searchWords: string[]
  scanOption: ScanOption
  information: (() => void) | null
  sample: ResultSample | null
}
