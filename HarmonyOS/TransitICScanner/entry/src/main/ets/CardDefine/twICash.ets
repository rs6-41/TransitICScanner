import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const twICash: CardInfo = {
  logo: "twICash",
  title: $r('app.string.card_list_tw_icash'),
  name: "cardList.twICash",
  sortName: "cardList.twICash.sortName",
  area: AreaType.tw,
  countryCode: ["tw"],
  prefectures: null,
  regionOption: null,
  description: "cardList.twICash.description",
  scannedDescription: "twICash.scand.description",
  searchWords: ["cardList.area.tw", "aijinka", "ㄞˋㄐㄧㄣㄎㄚˇ"],
  scanOption: {
    id: CardID.twICash,
    nameShort: "twICash.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso14443],
    felicaSystemCodes: null,
    historyCount: 20,
    currencyType: CurrencyType.ntd,
    converter: ConverterType.twICash,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 980.0,
    idm: "7311235747421931",
    type: "",
    history: [
      {
        processType: 0x00, date: sampleDay2, balance: 1000.0, amount: 500.0, lineIn: 0x11, stationIn: 0x11,
        lineOut: 0x11, stationOut: 0x11, transactionId: 151, mappingID: "THR"},
      {
        processType: 0x00, date: sampleDay3, balance: 980.0, amount: 20.0, lineIn: 0x11, stationIn: 0x11,
        lineOut: 0x11, stationOut: 0x11, transactionId: 152, mappingID: "TRT"},
    ]
  }
}
