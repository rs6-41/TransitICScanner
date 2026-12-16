import Foundation
import CoreNFC
import SwiftUI

//MARK: Octopus
let hkOctopus = CardInfo(
    logo: "hkOctopus",
    name: "cardList.hkOctopus",
    sortName: "cardList.hkOctopus.sortName",
    area: .hk,
    countryCode: ["hk"],
    prefectures: nil,
    regionOption: nil,
    description: "cardList.hkOctopus.description",
    scannedDescription: "",
    searchWords: ["badatong", "baat3daat6tung1", "baatdaattung"],
    scanOption: ScanOption(
        id: .hkOctopus,
        nameShort: "hkOctopus.short",
        scanType: .nfc,
        pollingOption: [.iso18092],
        felicaSystemCodes: ["8008"],
        historyCount: 0,
        currencyType: .hkd,
        converter: .hkOctopus,
        scrapingView: nil
    ),
    information: nil,
    sample:
        ResultSample(
            balance: 300.0,
            idm: "012467574734EB05",
            type: "",
            history: []
        )

)

@MainActor
extension NFCScannerModel {
    func hkOctopusRead(_ felicaTag: any FeliCaTagReading) async -> ScanResult? {
        let info = await hkOctopusInfo(felicaTag)

        // 残高が読めない場合は 0 円として扱わず読取失敗にする
        guard let balance = await hkOctopusBalance(felicaTag) else {
            return nil
        }

        return ScanResult(
            balance: Double(balance),
            isHistory: false,
            history: nil,
            info: info,
            converter: hkOctopus.scanOption.converter,
            isLastHide: false,
            description: hkOctopus.scannedDescription,
            savedAt: Date.now
        )
    }
    func hkOctopusBalance(_ tag: any FeliCaTagReading) async -> Double? {
        await withCheckedContinuation { c in
            tag.readWithoutEncryption(
                serviceCodeList: [Data(HkOctopusProtocol.balanceService)],
                blockList: HkOctopusProtocol.balanceBlocks(1).flatMap { $0 }.map { Data($0) }
            ) { status1, status2, data, error in

                if let error {
                    Log.debug(error)
                }

                guard error == nil,
                    status1 == 0,
                    status2 == 0,
                    let d = data.first,
                    d.count >= 4
                else {
                    c.resume(returning: nil)
                    return
                }

                Log.debug(d.map { String(format: "%02X", $0) }.joined(separator: " "))

                let b = [UInt8](d)

                guard let fields = HkOctopusProtocol.balance(b) else {
                    c.resume(returning: nil)
                    return
                }

                // Octopus stores the value in 0.1 HKD units and includes the HK$50 deposit.
                let displayBalance = Double(fields.balanceTenths) / 10.0

                c.resume(returning: displayBalance)
            }
        }
    }
    func hkOctopusInfo(_ tag: any FeliCaTagReading) async -> ResultCardInfo? {

        let idm = tag.currentIDm
            .map { String(format: "%02X", $0) }
            .joined()

        Log.debug("IDm:", idm)

        return ResultCardInfo(
            idm: idm,
            name: hkOctopus.name,
            nameShort: hkOctopus.scanOption.nameShort,
            currencyType: hkOctopus.scanOption.currencyType,
            type: "",
            serial: nil,
            version: nil,
            validDate: nil,
            issueInfo: IssueInfo(region: hkOctopus.area.rawValue)
        )
    }
}
