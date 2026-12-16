import { CardInfo } from '../CardInfo'
import { RegionType } from '../CardDefine/Area'
import { cardsIn } from '../CardDefine/ScannerBranch'
import { ResultSample } from '../Result/ResultSample'
import { ResultView } from '../Result/ResultView'

interface ResultRoute {
  card: CardInfo
  result: ResultSample
}

interface Region {
  id: RegionType
  title: Resource
}

const regions: Region[] = [
  { id: RegionType.eastAsia, title: $r('app.string.region_east_asia') },
  { id: RegionType.southEastAsia, title: $r('app.string.region_south_east_asia') },
  { id: RegionType.northAmerica, title: $r('app.string.region_north_america') }
]

// スキャンタブの中身（旧 pages/Index）。カード一覧から結果画面へ NavPathStack で遷移する。
@Component
export struct CardListTab {
  private stack: NavPathStack = new NavPathStack()

  showResult(card: CardInfo): void {
    const fallback: ResultSample = { balance: 0, idm: '0000000000000000', type: '', history: [] }
    const route: ResultRoute = { card: card, result: card.sample ?? fallback }
    this.stack.pushPathByName('result', route)
  }

  @Builder
  notice() {
    Text($r('app.string.card_list_notice'))
      .fontSize(12).fontColor($r('sys.color.font_secondary')).padding(16)
  }

  @Builder
  cardRows(region: RegionType) {
    ForEach(cardsIn(region), (card: CardInfo) => {
      ListItem() {
        Row({ space: 16 }) {
          SymbolGlyph($r('sys.symbol.creditcard')).fontSize(24).fontColor([$r('sys.color.font_emphasize')])
          Text(card.title).layoutWeight(1)
        }.width('100%').padding(16)
      }.onClick(() => { this.showResult(card) })
    }, (card: CardInfo) => card.scanOption.id)
  }

  @Builder
  destination(name: string, param: Object) {
    if (name === 'result') {
      NavDestination() {
        ResultView({ card: (param as ResultRoute).card, result: (param as ResultRoute).result, stack: this.stack })
      }.hideTitleBar(true)
    } else {
      NavDestination() {
        List() {
          this.cardRows((param as Region).id)
          if ((param as Region).id === RegionType.eastAsia) {
            ListItem() {
              Text($r('app.string.region_japan_local')).fontSize(14).fontColor($r('sys.color.font_emphasize')).padding(16)
            }
            this.cardRows(RegionType.japanLocal)
          }
          ListItem() {
            this.notice()
          }
        }.width('100%').height('100%')
      }.title((param as Region).title)
    }
  }

  build() {
    Navigation(this.stack) {
      List() {
        ListItem() {
          Text($r('app.string.other_regions')).fontSize(14).fontColor($r('sys.color.font_emphasize')).padding(16)
        }
        ForEach(regions, (region: Region) => {
          ListItem() {
            Row({ space: 16 }) {
              SymbolGlyph($r('sys.symbol.worldclock')).fontSize(24).fontColor([Color.White])
                .padding(8).backgroundColor('#1565C0').borderRadius(12)
              Text(region.title).layoutWeight(1)
              SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(16)
            }.width('100%').padding({ left: 16, right: 16, top: 8, bottom: 8 })
          }.onClick(() => { this.stack.pushPathByName('region', region) })
        }, (region: Region) => region.id)
        ListItem() {
          this.notice()
        }
      }.height('100%').width('100%')
    }.title($r('app.string.card_list_title')).titleMode(NavigationTitleMode.Mini)
    .mode(NavigationMode.Stack).navDestination(this.destination)
  }
}
