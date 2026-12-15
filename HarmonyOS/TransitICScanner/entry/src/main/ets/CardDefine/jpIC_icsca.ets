import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const jpIC_icsca: CardInfo = {
  logo: "jpIC_icsca",
  title: $r('app.string.card_list_jp_ic_icsca'),
  name: "cardList.jpIC_icsca",
  sortName: "cardList.jpIC_icsca.sortName",
  area: AreaType.jp,
  countryCode: ["jp"],
  prefectures: ["Miyagi"],
  regionOption: null,
  description: "cardList.jpIC_icsca.description",
  scannedDescription: "jpIC.scand.description",
  searchWords: ["locate.prefecture.Miyagi", "いくすか", "card.icsca", "いくすか", "仙台", "sendai", "せんだい"],
  scanOption: {
    id: CardID.jpIC_icsca,
    nameShort: "jpIC_icsca.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["0003"],
    historyCount: 20,
    currencyType: CurrencyType.jpy,
    converter: ConverterType.jpIC
  },
  information: null,
  sample: {
    balance: 500.0,
    idm: "0112E0D1C4B93A10",
    type: "card.icsca",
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
