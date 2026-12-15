import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { RegionType } from './Area'

export const idKAI: CardInfo = {
  logo: "idKAI",
  title: $r('app.string.card_list_id_kai'),
  name: "cardList.idKAI",
  sortName: "cardList.idKAI.sortName",
  area: AreaType.id,
  countryCode: ["id"],
  prefectures: ["Jakarta"],
  regionOption: RegionType.southEastAsia,
  description: "cardList.idKAI.description",
  scannedDescription: "idKAI.scand.description",
  searchWords: ["KAI", "Commuter", "Kartu Multi Trip", "KMT", "Jakarta", "Indonesia"],
  scanOption: {
    id: CardID.idKAI,
    nameShort: "idKAI.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso18092],
    felicaSystemCodes: ["90B7"],
    historyCount: 20,
    currencyType: CurrencyType.idr,
    converter: ConverterType.idKAI,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 4000.0,
    idm: "0127FFFFFFFF6EAB",
    type: "card.idKAI",
    history: []
  }
}
