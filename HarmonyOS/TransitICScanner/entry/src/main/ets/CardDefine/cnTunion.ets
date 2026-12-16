import { CardInfo, AreaType, CardID, ScanType, PollingOption, CurrencyType, ConverterType } from '../CardInfo'
import { sampleDay2, sampleDay3 } from '../Result/ResultSample'

export const cnTunion: CardInfo = {
  logo: "cnTunion_beijing",
  title: $r('app.string.card_list_cn_tunion'),
  name: "cardList.cnTunion",
  sortName: "cardList.cnTunion.sortName",
  area: AreaType.cn,
  countryCode: ["cn", "hk", "mo"],
  prefectures: null,
  regionOption: null,
  description: "cardList.cnTunion.description",
  scannedDescription: "",
  searchWords: ["zhongguojiaotonglianhe"],
  scanOption: {
    id: CardID.cnTunion,
    nameShort: "cnTunion.short",
    scanType: ScanType.nfc,
    pollingOption: [PollingOption.iso14443],
    felicaSystemCodes: null,
    historyCount: 20,
    currencyType: CurrencyType.rmb,
    converter: ConverterType.cnTunion,
    scrapingView: null
  },
  information: null,
  sample: {
    balance: 295.0,
    idm: "03104770012345678901",
    type: "上海公共交通卡",
    history: [
      {
        processType: 0x02,
        date: sampleDay2,
        balance: 300.0,
        amount: 100.0,
        lineIn: 0x11,
        stationIn: 0x11,
        lineOut: 0x11,
        stationOut: 0x11,
        transactionId: 151
      },
      {
        processType: 0x04,
        date: sampleDay3,
        balance: 295.0,
        amount: 15.0,
        lineIn: 0x11,
        stationIn: 0x11,
        lineOut: 0x11,
        stationOut: 0x11,
        transactionId: 152
      },
    ]
  }
}
