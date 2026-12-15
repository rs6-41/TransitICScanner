import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'

export const hkOctopus: CardInfo = {
  logo: "hkOctopus",
  title: $r('app.string.card_list_hk_octopus'),
  name: "cardList.hkOctopus",
  sortName: "cardList.hkOctopus.sortName",
  area: AreaType.hk,
  countryCode: ["hk"],
  prefectures: null,
  regionOption: null,
  description: "cardList.hkOctopus.description",
  scannedDescription: "",
  searchWords: ["badatong", "baat3daat6tung1", "baatdaattung"],
  scanOption: {
    id: CardID.hkOctopus,
    nameShort: "hkOctopus.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["8008"],
    historyCount: 0,
    currencyType: CurrencyType.hkd,
    converter: ConverterType.hkOctopus,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 300.0,
    idm: "012467574734EB05",
    type: "",
    history: []
  }
}
