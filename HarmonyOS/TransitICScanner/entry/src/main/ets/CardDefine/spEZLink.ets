import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'

export const spEZLink: CardInfo = {
  logo: "spEZLink",
  title: $r('app.string.card_list_sp_ezlink'),
  name: "cardList.spEZLink",
  sortName: "cardList.spEZLink",
  area: AreaType.sg,
  countryCode: ["sg"],
  prefectures: null,
  regionOption: null,
  description: "cardList.spEZLink.description",
  scannedDescription: "",
  searchWords: ["EZ-Link", "EZLink", "CEPAS"],
  scanOption: {
    id: CardID.spEZLink,
    nameShort: "cardList.spEZLink",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso14443],
    felicaSystemCodes: null,
    historyCount: 32,
    currencyType: CurrencyType.sgd,
    converter: ConverterType.spEZLink,
    scrapingView: null
  },
  information: null,
  sample: null
}
