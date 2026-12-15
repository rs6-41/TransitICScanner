import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { RegionType } from './Area'
import { sampleDay1, sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const jpIC: CardInfo = {
  logo: "jpIC_suica",
  title: $r('app.string.card_list_jp_ic'),
  name: "cardList.jpIC",
  sortName: "cardList.jpIC.sortName",
  area: AreaType.jp,
  countryCode: ["jp"],
  prefectures: null,
  regionOption: RegionType.eastAsia,
  description: "cardList.jpIC.description",
  scannedDescription: "jpIC.scand.description",
  searchWords: [
    "card.suica", "jpIC_suica", "card.pasmo", "card.icoca", "card.toica", "card.nimoca", "card.manaca", "すいか",
    "ぱすも", "いこか", "といか", "にもか", "まなか", "はやかけん", "info.jpIC.cardName.welcome_suica",
    "info.jpIC.cardName.tourist_pasmo", "cardList.area.jp", "card.company.jr", "じぇーあーる", "にほん", "スイカ", "パスモ", "イコカ",
    "トイカ", "ニモカ", "マナカ", "ハヤカケン", "suika", "pasumo", "ikoka", "toika", "nimoka", "manaka",
  ],
  scanOption: {
    id: CardID.jpIC,
    nameShort: "jpIC.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["0003"],
    historyCount: 20,
    currencyType: CurrencyType.jpy,
    converter: ConverterType.jpIC,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 1099.0,
    idm: "0112031212345678",
    type: "card.suica",
    history: [
      {
        processType: 0x19, date: sampleDay1, balance: 1000.0, amount: null, lineIn: 0x00, stationIn: 0x00,
        lineOut: 0x00, stationOut: 0x00, transactionId: 150},
      {
        processType: 0x02, date: sampleDay2, balance: 1500.0, amount: null, lineIn: 0x03, stationIn: 0x0D,
        lineOut: 0x00, stationOut: 0x00, transactionId: 151},
      {
        processType: 0x16, date: sampleDay3, balance: 1099.0, amount: null, lineIn: 0x03, stationIn: 0x0D,
        lineOut: 0x25, stationOut: 0x07, transactionId: 152},
    ]
  }
}
