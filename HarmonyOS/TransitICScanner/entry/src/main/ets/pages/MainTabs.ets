import { CardListTab } from '../tabs/CardListTab'

// 幅 600vp 以上（タブレット・PC 相当の幅）は画面左の縦タブに切り替える。
// 閾値は Android 版の wideScreenMinWidthDp と揃えている。
const WIDE_MIN_WIDTH_VP: number = 600

// iOS の TabView（スキャン / 履歴 / 設定）に対応する。開発用のツールタブはこのアプリでは出さない。
@Entry
@Component
struct MainTabs {
  @State currentIndex: number = 0
  @State isWide: boolean = false

  @Builder
  tabItem(index: number, label: Resource, icon: Resource) {
    Column({ space: 4 }) {
      SymbolGlyph(icon)
        .fontSize(24)
        .fontColor([this.currentIndex === index ? $r('sys.color.font_emphasize') : $r('sys.color.font_secondary')])
      Text(label)
        .fontSize(12)
        .fontColor(this.currentIndex === index ? $r('sys.color.font_emphasize') : $r('sys.color.font_secondary'))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Tabs({ barPosition: this.isWide ? BarPosition.Start : BarPosition.End, index: this.currentIndex }) {
      TabContent() {
        CardListTab()
      }
      .tabBar(this.tabItem(0, $r('app.string.tab_scan'), $r('sys.symbol.wave_3_right')))

      TabContent() {
        PlaceholderTab({ title: $r('app.string.tab_history') })
      }
      .tabBar(this.tabItem(1, $r('app.string.tab_history'), $r('sys.symbol.creditcard')))

      TabContent() {
        PlaceholderTab({ title: $r('app.string.tab_setting') })
      }
      .tabBar(this.tabItem(2, $r('app.string.tab_setting'), $r('sys.symbol.gear')))
    }
    .vertical(this.isWide)
    .onChange((index: number) => {
      this.currentIndex = index
    })
    .width('100%')
    .height('100%')
    .onAreaChange((oldArea: Area, newArea: Area) => {
      this.isWide = (newArea.width as number) >= WIDE_MIN_WIDTH_VP
    })
  }
}

// 表示先の画面はまだ空。タイトルだけ置いておく。
@Component
struct PlaceholderTab {
  @Prop title: Resource

  build() {
    Navigation() {
    }
    .title(this.title)
    .titleMode(NavigationTitleMode.Mini)
    .width('100%')
    .height('100%')
  }
}
