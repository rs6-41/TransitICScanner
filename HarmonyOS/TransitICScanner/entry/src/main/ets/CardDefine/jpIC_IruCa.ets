import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const jpIC_IruCa: CardInfo = {
  logo: "jpIC_iruca",
  title: $r('app.string.card_list_jp_ic_iru_ca'),
  name: "cardList.jpIC_IruCa",
  sortName: "cardList.jpIC_IruCa.sortName",
  area: AreaType.jp,
  countryCode: ["jp"],
  prefectures: ["Kagawa"],
  regionOption: null,
  description: "cardList.jpIC_IruCa.description",
  scannedDescription: "jpIC.scand.description",
  searchWords: [
    "locate.prefecture.Kagawa", "かがわ", "card.IruCa", "いるか", "card.company.kotoden", "カガワ", "イルカ", "iruka", "kagawa",
    "ことでん", "高松琴平",
  ],
  scanOption: {
    id: CardID.jpIC_IruCa,
    nameShort: "jpIC_IruCa.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["DE80"],
    historyCount: 20,
    currencyType: CurrencyType.jpy,
    converter: ConverterType.jpIC
  },
  information: null,
  sample: {
    balance: 500.0,
    idm: "0112E1232B35A10",
    type: "card.IruCa",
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
