import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay1, sampleDay2 } from '../Result/ResultSample'

export const jpOKICA: CardInfo = {
  logo: "jpOKICA",
  title: $r('app.string.card_list_jp_okica'),
  name: "cardList.jpOKICA",
  sortName: "cardList.jpOKICA.sortName",
  area: AreaType.jp,
  countryCode: ["jp"],
  prefectures: ["Okinawa"],
  regionOption: null,
  description: "cardList.jpOKICA.description",
  scannedDescription: "jpIC.scand.description",
  searchWords: ["card.OKICA", "おきか", "オキカ", "ゆいレール", "那覇", "琉球"],
  scanOption: {
    id: CardID.jpOKICA,
    nameShort: "jpOKICA.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["8FC1"],
    historyCount: 20,
    currencyType: CurrencyType.jpy,
    converter: ConverterType.jpOKICA,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 1200.0,
    idm: "0405820A9A93CDEF",
    type: "card.OKICA",
    history: [
      {
        processType: 0x01, processType4: 0x16010002, date: sampleDay2, balance: 1200.0, amount: null,
        lineIn: 0x00, stationIn: 0x00, lineOut: 0x00, stationOut: 0x00, transactionId: 152
      },
      {
        processType: 0x01, processType4: 0x08020000, date: sampleDay1, balance: 1500.0, amount: null,
        lineIn: 0x00, stationIn: 0x00, lineOut: 0x00, stationOut: 0x00, transactionId: 151
      },
    ]
  }
}
