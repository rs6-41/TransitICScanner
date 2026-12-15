import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const jpRapica: CardInfo = {
  logo: "jpRapica",
  title: $r('app.string.card_list_jp_rapica'),
  name: "cardList.jpRapica",
  sortName: "cardList.jpRapica.sortName",
  area: AreaType.jp,
  countryCode: ["jp"],
  prefectures: ["Kagoshima"],
  regionOption: null,
  description: "cardList.jpRapica.description",
  scannedDescription: "jpRapica.scand.description",
  searchWords: [
    "locate.prefecture.Kagoshima", "かごしま", "カゴシマ", "鹿児島", "kagoshima",
    "らぴか", "ラピカ", "Rapica", "いわさき", "いわさきICカード",
    "市電", "市バス", "南国交通", "JR九州バス",
  ],
  scanOption: {
    id: CardID.jpRapica,
    nameShort: "jpRapica.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["9481", "8194"],
    historyCount: 16,
    currencyType: CurrencyType.jpy,
    converter: ConverterType.jpRapica,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 1750.0,
    idm: "0102030405060708",
    type: "",
    history: [
      {
        processType: 0x41, processType4: 0x101E8610, date: sampleDay3, balance: 1750.0, amount: null,
        lineIn: 0, stationIn: 0, lineOut: 0, stationOut: 0, transactionId: 0},
      {
        processType: 0x30, processType4: 0x101E8530, date: sampleDay3, balance: 1910.0, amount: null,
        lineIn: 0, stationIn: 0, lineOut: 0, stationOut: 0, transactionId: 0},
      {
        processType: 0x40, processType4: 0x10000000, date: sampleDay2, balance: 2750.0, amount: null,
        lineIn: 0, stationIn: 0, lineOut: 0, stationOut: 0, transactionId: 0},
    ]
  }
}
