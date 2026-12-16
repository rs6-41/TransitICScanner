import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const jpDoCard: CardInfo = {
  logo: "jpDoCard",
  title: $r('app.string.card_list_jp_do_card'),
  name: "cardList.jpDoCard",
  sortName: "cardList.jpDoCard.sortName",
  area: AreaType.jp,
  countryCode: ["jp"],
  prefectures: ["Hokkaido"],
  regionOption: null,
  description: "cardList.jpDoCard.description",
  scannedDescription: "jpIC.scand.description",
  searchWords: ["locate.prefecture.Hokkaido"],
  scanOption: {
    id: CardID.jpDoCard,
    nameShort: "jpDoCard.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["8DB6"],
    historyCount: 20,
    currencyType: CurrencyType.jpy,
    converter: ConverterType.jpDoCard
  },
  information: null,
  sample: {
    balance: 500.0,
    idm: "0112E09999B35A10",
    type: "card.DoCard",
    history: [
      {
        processType: 0x08,
        date: sampleDay2,
        balance: 1100.0,
        amount: null,
        lineIn: 0x11,
        stationIn: 0x11,
        lineOut: 0x11,
        stationOut: 0x11,
        transactionId: 151
      },
      {
        processType: 0x02,
        date: sampleDay3,
        balance: 500.0,
        amount: null,
        lineIn: 0x11,
        stationIn: 0x11,
        lineOut: 0x11,
        stationOut: 0x11,
        transactionId: 152
      },
    ]
  }
}
