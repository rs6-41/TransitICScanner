import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const jpNplus: CardInfo = {
  logo: "jpNplus",
  title: $r('app.string.card_list_jp_nplus'),
  name: "cardList.jpNplus",
  sortName: "cardList.jpNplus.sortName",
  area: AreaType.jp,
  countryCode: ["jp"],
  prefectures: ["Nagasaki"],
  regionOption: null,
  description: "cardList.jpNplus.description",
  scannedDescription: "jpIC.scand.description",
  searchWords: ["locate.prefecture.Nagasaki", "ながさき", "ナガサキ", "nagasaki", "Tカード", "県営バス"],
  scanOption: {
    id: CardID.jpNplus,
    nameShort: "jpNplus.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["93EC"],
    historyCount: 20,
    currencyType: CurrencyType.jpy,
    converter: ConverterType.jpNplus,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 2300.0,
    idm: "01100A9183740114",
    type: "",
    history: [
      {
        processType: 0x50, date: sampleDay2, balance: 1500.0, amount: null, lineIn: 0x11, stationIn: 0x11,
        lineOut: 0x11, stationOut: 0x11, transactionId: 151},
      {
        processType: 0x50, date: sampleDay2, balance: 2500.0, amount: null, lineIn: 0x11, stationIn: 0x11,
        lineOut: 0x11, stationOut: 0x11, transactionId: 152},
      {
        processType: 0x40, date: sampleDay3, balance: 2300.0, amount: null, lineIn: 0x11, stationIn: 0x11,
        lineOut: 0x11, stationOut: 0x11, transactionId: 153},
    ]
  }
}
