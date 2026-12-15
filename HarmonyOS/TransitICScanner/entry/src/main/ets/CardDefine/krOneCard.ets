import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const krOneCard: CardInfo = {
  logo: "krOneCard_tmoney",
  title: $r('app.string.card_list_kr_one_card'),
  name: "cardList.krOneCard",
  sortName: "cardList.krOneCard.sortName",
  area: AreaType.kr,
  countryCode: ["kr"],
  prefectures: null,
  regionOption: null,
  description: "cardList.krOneCard.description",
  scannedDescription: "",
  searchWords: [
    "info.krOneCard.cardName.t-money", "info.krOneCard.cardName.ezl", "info.krOneCard.cardName.reil_plus",
    "info.krOneCard.cardName.onepass", "info.krOneCard.cardName.wowpass", "cardList.krOneCard",
  ],
  scanOption: {
    id: CardID.krOneCard,
    nameShort: "krOneCard.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso14443],
    felicaSystemCodes: null,
    historyCount: 20,
    currencyType: CurrencyType.krw,
    converter: ConverterType.krOneCard,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 10000.0,
    idm: "1041014985038535",
    type: "card.tmoney",
    history: [
      {
        processType: 0x02, date: sampleDay2, balance: 15000.0, amount: 10000.0, lineIn: 0x11, stationIn: 0x11,
        lineOut: 0x11, stationOut: 0x11, transactionId: 151},
      {
        processType: 0x01, date: sampleDay3, balance: 10000.0, amount: 5000.0, lineIn: 0x11, stationIn: 0x11,
        lineOut: 0x11, stationOut: 0x11, transactionId: 152},
    ]
  }
}
