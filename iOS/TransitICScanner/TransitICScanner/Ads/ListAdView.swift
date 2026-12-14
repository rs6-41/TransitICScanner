import SwiftUI

#if !targetEnvironment(macCatalyst)
struct ListAdView: View {
    @StateObject private var nativeAdManager = NativeAdManager()
    @ObservedObject private var consent = AdConsentManager.shared

    @Binding var deleteAds: Bool
    @State var isDisplayMyAppAdd = true
    @EnvironmentObject var ads: AdsModel

    @Environment(\.colorScheme) private var colorScheme
    @State var colorSchemeID = 0

    @State var myAppsAd = myAppsAds.randomElement()

    private var canLoadAds: Bool {
        consent.canRequestAds && !deleteAds
    }

    var body: some View {
        Group {
            if !deleteAds {
                Section() {
                    VStack {
                        if !consent.canRequestAds {
                            myAppsAd
                                .id(colorSchemeID)
                        } else if let nativeAd = nativeAdManager.ad {
                            NativeAdRepresentable(nativeAd: nativeAd)
                                .background {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(.quaternary.opacity(0.35))
                                }
                                .overlay {
                                    RoundedRectangle(cornerRadius: 12)
                                        .strokeBorder(.quaternary)
                                        .allowsHitTesting(false)
                                }
                        } else if nativeAdManager.loadCompleted {
                            ZStack {
                                if isDisplayMyAppAdd {
                                    myAppsAd
                                        .id(colorSchemeID)
                                }
                                BannerAdsView(loadingError: $isDisplayMyAppAdd)
                                    .id(colorSchemeID)
                            }
                        } else {
                            PlaceholderAdsView(
                                icon: UIImage(named: "twICash"), headline: String("Placeholder"),
                                bodyText: String("PlaceholderPlaceholder"), callToAction: String("Placeholder")
                            )
                            .redacted(reason: .placeholder)
                            .id(colorSchemeID)
                        }
                    }
                    .onChange(of: colorScheme) {
                        colorSchemeID += 1
                    }
                } header: {
                    HStack {
                        if !canLoadAds || nativeAdManager.ad == nil {
                            Text(LocalizedStringKey("ads"))
                        }
                        Spacer()
                        if adDeleteDisplay {
                            Button(action: {
                                ads.isDeleteAdsSheet = true
                            }) {
                                HStack(spacing:2) {
                                    Image(systemName:"xmark")
                                        .font(.system(size:11))
                                    Text(LocalizedStringKey("ads.delete"))
                                        .font(.system(size:14))
                                }
                                .fontWeight(.semibold)
                            }
                            .buttonStyle(.bordered)
                            .tint(.red)
                        }
                    }
                }
            }
        }
        .task(id: canLoadAds) {
            guard canLoadAds else {
                nativeAdManager.reset()
                return
            }
            nativeAdManager.loadAd()
        }
        .task(id: canLoadAds ? nativeAdManager.nextRequest : nil) {
            guard canLoadAds, let nextRequest = nativeAdManager.nextRequest else {
                return
            }
            do {
                try await ContinuousClock().sleep(until: nextRequest)
                try Task.checkCancellation()
                nativeAdManager.loadAd()
            } catch {
                return
            }
        }
    }

}

#endif
