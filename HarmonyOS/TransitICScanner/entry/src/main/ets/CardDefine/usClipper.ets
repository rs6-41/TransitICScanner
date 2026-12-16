import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const usClipper: CardInfo = {
  logo: "usClipper",
  title: $r('app.string.card_list_us_clipper'),
  name: "cardList.usClipper",
  sortName: "cardList.usClipper.sortName",
  area: AreaType.us,
  countryCode: ["us"],
  prefectures: ["CA"],
  regionOption: null,
  description: "cardList.usClipper.description",
  scannedDescription: "",
  searchWords: [
    "clipper", "くりっぱー", "クリッパー", "サンフランシスコ", "san francisco",
    "bay area", "california", "BART", "Muni", "Caltrain",
  ],
  scanOption: {
    id: CardID.usClipper,
    nameShort: "usClipper.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso14443],
    felicaSystemCodes: null,
    historyCount: 20,
    currencyType: CurrencyType.usd,
    converter: ConverterType.usClipper,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 12.5,
    idm: "04A1B2C3D4E5F6",
    type: "",
    history: [
      {
        processType: 0x02, processType4: 0x00040061, date: sampleDay3, balance: 12.5, amount: -2.85,
        lineIn: 0, stationIn: 0, lineOut: 0, stationOut: 0, transactionId: 2},
      {
        processType: 0x01, processType4: 0x00040000, date: sampleDay2, balance: 15.35, amount: 20.0,
        lineIn: 0, stationIn: 0, lineOut: 0, stationOut: 0, transactionId: 1},
    ]
  }
}
