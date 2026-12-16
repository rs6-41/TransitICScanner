import { AreaType, CardInfo } from '../CardInfo'
import { RegionType } from './Area'
import { jpIC } from './jpIC'
import { cnTunion } from './cnTunion'
import { hkOctopus } from './hkOctopus'
import { twICash } from './twICash'
import { krOneCard } from './krOneCard'
import { jpIC_icsca } from './jpIC_icsca'
import { jpDoCard } from './jpDoCard'
import { jpOKICA } from './jpOKICA'
import { jpIC_SAPICA } from './jpIC_SAPICA'
import { jpIC_IruCa } from './jpIC_IruCa'
import { jpRapica } from './jpRapica'
import { jpNplus } from './jpNplus'
import { usClipper } from './usClipper'
import { idKAI } from './idKAI'
import { spEZLink } from './spEZLink'

export const cards: CardInfo[] = [
  jpIC,
  cnTunion,
  hkOctopus,
  twICash,
  krOneCard,
  jpIC_icsca,
  jpDoCard,
  jpOKICA,
  jpIC_SAPICA,
  jpIC_IruCa,
  jpRapica,
  jpNplus,
  usClipper,
  idKAI,
  spEZLink
]

const areas = [AreaType.kr, AreaType.tw, AreaType.cn, AreaType.jp, AreaType.hk, AreaType.id, AreaType.sg, AreaType.us]
const prefectures = ['Hokkaido', 'Miyagi', 'Kagawa', 'Nagasaki', 'Kagoshima', 'Okinawa']

function regionOf(card: CardInfo): RegionType {
  if (card.regionOption !== null) {
    return card.regionOption
  }
  switch (card.area) {
    case AreaType.jp: return RegionType.japanLocal
    case AreaType.id:
    case AreaType.sg: return RegionType.southEastAsia
    case AreaType.us: return RegionType.northAmerica
    default: return RegionType.eastAsia
  }
}

export function cardsIn(region: RegionType): CardInfo[] {
  return cards.filter((card: CardInfo) => regionOf(card) === region).sort((a: CardInfo, b: CardInfo) => {
    if (region === RegionType.japanLocal) {
      return prefectures.indexOf(a.prefectures?.[0] ?? '') - prefectures.indexOf(b.prefectures?.[0] ?? '')
    }
    return areas.indexOf(a.area) - areas.indexOf(b.area)
  })
}
