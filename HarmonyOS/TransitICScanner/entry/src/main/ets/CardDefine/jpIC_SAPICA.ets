import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const jpIC_SAPICA: CardInfo = {
  logo: "jpIC_SAPICA",
  title: $r('app.string.card_list_jp_ic_sapica'),
  name: "cardList.jpIC_SAPICA",
  sortName: "cardList.jpIC_SAPICA.sortName",
  area: AreaType.jp,
  countryCode: ["jp"],
  prefectures: ["Hokkaido"],
  regionOption: null,
  description: "cardList.jpIC_SAPICA.description",
  scannedDescription: "jpIC.scand.description",
  searchWords: [
    "locate.prefecture.Hokkaido", "jp.sapporo", "さっぽろ", "card.SAPICA", "さぴか", "サッポロ", "サピカ", "sapporo", "hokkaido",
  ],
  scanOption: {
    id: CardID.jpIC_SAPICA,
    nameShort: "jpIC_SAPICA.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["865E"],
    historyCount: 20,
    currencyType: CurrencyType.jpy,
    converter: ConverterType.jpIC
  },
  information: null,
  sample: {
    balance: 500.0,
    idm: "0112E0D1C2B35A10",
    type: "card.SAPICA",
    history: [
      {
        processType: 0x02, date: sampleDay2, balance: 1100.0, amount: null, lineIn: 0x11, stationIn: 0x11,
        lineOut: 0x11, stationOut: 0x11, transactionId: 151},
      {
        processType: 0x16, date: sampleDay3, balance: 500.0, amount: null, lineIn: 0x11, stationIn: 0x11,
        lineOut: 0x11, stationOut: 0x11, transactionId: 152},
    ]
  }
}
