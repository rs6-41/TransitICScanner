import SwiftUI
#if !targetEnvironment(macCatalyst)
import GoogleMobileAds
#endif
import AppTrackingTransparency

let debugBannerUnitID = "ca-app-pub-3940256099942544/2435281174"
var activeBannerUnitID = bannerUnitID

struct BannerAdsView: View {
    @State var adsHeight: CGFloat = 50.0
    @StateObject private var debugModel = DebugModel()
    @Binding var loadingError: Bool
    @ObservedObject private var consent = AdConsentManager.shared

    var body: some View {
        if consent.canRequestAds {
            bannerContent
        }
    }

    private var bannerContent: some View {
        GeometryReader { geometry in
            let adSize = currentOrientationAnchoredAdaptiveBanner(
                width: geometry.size.width
            )

            BannerViewContainer(
                adSize: adSize,
                loadingError: $loadingError
            )
            .frame(height: adSize.size.height)
            .onAppear {
                adsHeight = adSize.size.height
            }
        }
        .frame(height: adsHeight)
    }
}

struct BannerAdsViewPreviews: PreviewProvider {
    static var previews: some View {
        BannerAdsView(
            loadingError: .constant(false)
        )
    }
}

private struct BannerViewContainer: UIViewRepresentable {
    typealias UIViewType = BannerView

    let adSize: AdSize
    @Binding var loadingError: Bool

    init(
        adSize: AdSize,
        loadingError: Binding<Bool>
    ) {
        self.adSize = adSize
        self._loadingError = loadingError
    }

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: adSize)

        banner.adUnitID = activeBannerUnitID
        banner.delegate = context.coordinator
        banner.load(Request())

        return banner
    }

    func updateUIView(
        _ uiView: BannerView,
        context: Context
    ) {}

    func makeCoordinator() -> BannerCoordinator {
        BannerCoordinator(self)
    }

    class BannerCoordinator: NSObject, BannerViewDelegate {
        let parent: BannerViewContainer

        init(_ parent: BannerViewContainer) {
            self.parent = parent
        }

        func bannerViewDidReceiveAd(_ bannerView: BannerView) {
            Log.debug("DID RECEIVE AD.")

            DispatchQueue.main.async {
                self.parent.loadingError = false
            }
        }

        func bannerView(
            _ bannerView: BannerView,
            didFailToReceiveAdWithError error: Error
        ) {
            let loadError = error as NSError
            Log.error("Banner ad load failed (\(loadError.domain), \(loadError.code))")
            Log.debug(loadError.localizedDescription)

            DispatchQueue.main.async {
                self.parent.loadingError = true
            }
        }
    }
}
