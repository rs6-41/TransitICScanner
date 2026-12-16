import { describe, expect, it } from '@ohos/hypium'
import { CurrencyType } from '../main/ets/CardInfo'
import { RegionType } from '../main/ets/CardDefine/Area'
import { cards, cardsIn } from '../main/ets/CardDefine/ScannerBranch'
import { jpRapica } from '../main/ets/CardDefine/jpRapica'
import { jpIC } from '../main/ets/CardDefine/jpIC'
import { usClipper } from '../main/ets/CardDefine/usClipper'
import { money, cardType } from '../main/ets/Result/Formatting'
import { balanceChange, sortedHistory } from '../main/ets/Result/ResultSample'

export default function transitTest() {
  describe('Transit', () => {
    it('regions', 0, () => {
      expect(cards.length).assertEqual(15)
      expect(cardsIn(RegionType.eastAsia).length).assertEqual(5)
      expect(cardsIn(RegionType.japanLocal).length).assertEqual(7)
      expect(cardsIn(RegionType.southEastAsia).length).assertEqual(2)
      expect(cardsIn(RegionType.northAmerica).length).assertEqual(1)
    })
    it('currency', 0, () => {
      expect(money(12.5, CurrencyType.usd)).assertEqual('$12.50')
      expect(money(-2.85, CurrencyType.usd)).assertEqual('-$2.85')
      expect(money(1099, CurrencyType.jpy)).assertEqual('1,099円')
      expect(money(10000, CurrencyType.krw)).assertEqual('₩10,000')
    })
    it('titles', 0, () => {
      expect(cardType('', 'Octopus')).assertEqual('Octopus')
      expect(cardType('card.SAPICA', 'SAPICA')).assertEqual('SAPICA')
      expect(cardType('card.suica', '交通系IC')).assertEqual('Suica')
    })
    it('history', 0, () => {
      const rows = sortedHistory(jpIC.sample!.history)
      expect(balanceChange(rows, 0)).assertEqual(-401)
      expect(balanceChange(rows, 2)).assertEqual(1000)
      expect(jpIC.sample!.history[0].transactionId).assertEqual(150)
      expect(balanceChange(sortedHistory(usClipper.sample!.history), 0)).assertEqual(-2.85)
      const duplicate = sortedHistory(jpRapica.sample!.history)
      expect(duplicate.length).assertEqual(3)
      expect(balanceChange(duplicate, 0)).assertEqual(-160)
    })
  })
}
