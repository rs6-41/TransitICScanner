import SwiftUI

// サンプルデータを取得する
func makeSampleResult(model: CardInfo) -> ScanResult? {
    guard let sample = model.sample else { return nil }
    let info = ResultCardInfo(
        idm: sample.idm, name: model.name, nameShort: model.scanOption.nameShort,
        displayName: localizedString(model.name),
        iconName: model.logo, currencyType: model.scanOption.currencyType, type: sample.type)
    let result = ScanResult(
        balance: sample.balance, isHistory: true, history: sample.history, info: info,
        converter: model.scanOption.converter, isLastHide: false, description: model.scannedDescription,
        savedAt: sampleScannedAt)
    return result
}

/// サンプル結果の読取日時
///
/// シミュレータではApp Store用の画面写真に合わせ、ステータスバーの時刻（9:41）に揃える。
private var sampleScannedAt: Date {
    #if targetEnvironment(simulator)
    Calendar.current.date(bySettingHour: 9, minute: 41, second: 0, of: Date.now) ?? Date.now
    #else
    Date.now
    #endif
}
