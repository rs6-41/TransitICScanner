import { CardInfo, CardID } from '../CardInfo'
import { ResultHistory, ResultSample, sortedHistory, balanceChange } from './ResultSample'
import { cardType, money, historyDate } from './Formatting'

const designs: SelectOption[] = [
  { value: 'Suica', icon: $r('app.media.jpic_suica') },
  { value: 'PASMO', icon: $r('app.media.jpic_pasmo') },
  { value: 'ICOCA', icon: $r('app.media.jpic_icoca') },
  { value: 'TOICA', icon: $r('app.media.jpic_toica') },
  { value: 'nimoca', icon: $r('app.media.jpic_nimoca') },
  { value: 'manaca', icon: $r('app.media.jpic_manaca') },
  { value: 'はやかけん', icon: $r('app.media.jpic_hayakaken') },
  { value: 'SUGOCA', icon: $r('app.media.jpic_sugoca') },
  { value: 'SAPICA', icon: $r('app.media.jpic_sapica') },
  { value: 'IruCa', icon: $r('app.media.jpic_iruca') },
  { value: 'icsca', icon: $r('app.media.jpic_icsca') }
]

function label(code: number): Resource {
  switch (code) {
    case 0x19: return $r('app.string.result_new')
    case 0x02: return $r('app.string.result_charge')
    case 0x16: return $r('app.string.result_ride')
    default: return $r('app.string.result_other')
  }
}

@Component
export struct ResultView {
  @Require result: ResultSample
  @Require card: CardInfo
  @Require stack: NavPathStack
  @State displayName: string = ''
  @State design: number = 0
  private type: string = ''
  private rows: ResultHistory[] = []

  aboutToAppear(): void {
    let title: string = this.card.scanOption.id
    try {
      title = this.getUIContext().getHostContext()?.resourceManager.getStringSync(this.card.title.id) ?? title
    } catch {
      title = this.card.scanOption.id
    }
    this.type = cardType(this.result.type, title)
    this.displayName = this.type
    this.rows = sortedHistory(this.result.history)
    const match = designs.findIndex((item: SelectOption) => item.value === this.type)
    this.design = Math.max(0, match)
  }

  @Builder
  info(title: Resource, value: ResourceStr) {
    Row() {
      Text(title).fontColor($r('sys.color.font_secondary')).layoutWeight(1)
      Text(value).copyOption(CopyOptions.LocalDevice)
    }.width('100%').padding(4)
  }

  @Builder
  historyRow(row: ResultHistory, change: number | null) {
    Row() {
      Text(label(row.processType ?? -1)).fontWeight(FontWeight.Medium)
      Text(historyDate(row.date)).fontColor($r('sys.color.font_secondary'))
    }.width('100%').justifyContent(FlexAlign.SpaceBetween)
    Row() {
      Text(money(row.balance, this.card.scanOption.currencyType))
      if (change !== null) {
        Text((change >= 0 ? '+' : '') + money(change, this.card.scanOption.currencyType))
          .fontColor(change >= 0 ? $r('app.color.positive') : $r('app.color.negative'))
      }
    }.width('100%').justifyContent(FlexAlign.SpaceBetween)
    Divider()
  }

  build() {
    Column() {
      Row({ space: 12 }) {
        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.chevron_left')).fontSize(22)
        }.backgroundColor(Color.Transparent).accessibilityText($r('app.string.back'))
        .onClick(() => { this.stack.pop() })
        Text(this.displayName.trim() || this.type).fontSize(20).fontWeight(FontWeight.Medium)
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).layoutWeight(1)
        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.checkmark')).fontSize(22)
        }.backgroundColor(Color.Transparent).accessibilityText($r('app.string.result_done'))
        .onClick(() => { this.stack.pop() })
      }.width('100%').height(56).padding({ left: 12, right: 12 })
      Scroll() {
        Column({ space: 14 }) {
          Text($r('app.string.result_name')).fontSize(14)
          TextInput({ text: this.displayName, placeholder: this.type })
            .onChange((value: string) => { this.displayName = value })
          Row({ space: 12 }) {
            Image(designs[this.design].icon).width(44).height(30).objectFit(ImageFit.Contain)
            Text($r('app.string.result_icon')).layoutWeight(1)
            Select(designs).selected(this.design).value(designs[this.design].value)
              .onSelect((index: number) => { this.design = index })
          }.width('100%')
          Text($r('app.string.result_info')).fontWeight(FontWeight.Medium)
          Row() {
            Text($r('app.string.result_balance')).layoutWeight(1).fontColor($r('app.color.balance_text'))
            Text(money(this.result.balance, this.card.scanOption.currencyType)).fontSize(28).fontColor($r('app.color.balance_text')).copyOption(CopyOptions.LocalDevice)
          }.width('100%').padding(20).backgroundColor($r('app.color.balance_bg')).borderRadius(16)
          this.info($r('app.string.result_category'), this.card.scanOption.id === CardID.jpIC ? $r('app.string.result_jpic') : this.card.title)
          this.info($r('app.string.result_type'), this.type)
          this.info($r('app.string.result_id'), this.result.idm)
          if (this.card.scanOption.historyCount > 0) {
            Text($r('app.string.result_limit', this.card.scanOption.historyCount))
              .fontSize(12).fontColor($r('sys.color.font_secondary'))
          }
          Text($r('app.string.result_history', this.rows.length)).fontWeight(FontWeight.Medium)
          ForEach(this.rows, (row: ResultHistory, index: number) => {
            this.historyRow(row, balanceChange(this.rows, index))
          }, (row: ResultHistory, index: number) => row.transactionId + '-' + index)
        }.alignItems(HorizontalAlign.Start).width('100%').padding(16)
      }.layoutWeight(1).align(Alignment.Top)
    }.width('100%').height('100%')
  }
}
