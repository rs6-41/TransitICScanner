import Foundation
import Combine
import GoogleMobileAds
import SwiftUI

let debugNativeAdUnitID =
    "ca-app-pub-3940256099942544/3986624511"

var activeNativeAdUnitID = NativeUnitID

final class NativeAdManager: NSObject, ObservableObject {
    @Published private(set) var ad: NativeAd?
    @Published private(set) var loadCompleted = false
    @Published private(set) var nextRequest: ContinuousClock.Instant?

    private var adLoader: AdLoader?

    private let clock = ContinuousClock()

    func reset() {
        adLoader = nil
        nextRequest = nil
        ad = nil
        loadCompleted = false
    }

    func loadAd() {
        guard AdConsentManager.shared.canRequestAds else {
            return
        }

        guard adLoader == nil, nextRequest.map({ clock.now >= $0 }) ?? true else {
            return
        }

        ad = nil

        let viewOptions =
            NativeAdViewAdOptions()

        viewOptions.preferredAdChoicesPosition =
            .topRightCorner

        let loader = AdLoader(
            adUnitID: activeNativeAdUnitID,
            rootViewController: nil,
            adTypes: [.native],
            options: [viewOptions]
        )

        loader.delegate = self
        adLoader = loader

        loader.load(Request())
    }
}

extension NativeAdManager: NativeAdLoaderDelegate {
    func adLoader(
        _ adLoader: AdLoader,
        didReceive nativeAd: NativeAd
    ) {
        guard self.adLoader === adLoader else {
            return
        }
        ad = nativeAd
        nextRequest = clock.now.advanced(by: .seconds(3600))
        loadCompleted = true
    }

    func adLoader(
        _ adLoader: AdLoader,
        didFailToReceiveAdWithError error: Error
    ) {
        let loadError = error as NSError
        Log.error("Native ad load failed (\(loadError.domain), \(loadError.code))")
        Log.debug(loadError.localizedDescription)

        guard self.adLoader === adLoader else {
            return
        }
        nextRequest = clock.now.advanced(by: .seconds(60))
        loadCompleted = true
    }

    func adLoaderDidFinishLoading(_ adLoader: AdLoader) {
        if self.adLoader === adLoader {
            self.adLoader = nil
        }
    }
}
