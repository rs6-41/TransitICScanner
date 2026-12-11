import SwiftUI

#if !targetEnvironment(macCatalyst)
struct ListAdView: View {
    @StateObject private var nativeAdManager = NativeAdManager()
    @ObservedObject private var consent = AdConsentManager.shared

    @Binding var deleteAds: Bool
    @State var isDisplayMyAppAdd = true
    @EnvironmentObject var ads: AdsModel

    @Environment(\.dismiss) private var dismiss

    @Environment(\.colorScheme) private var colorScheme
    @State var colorSchemeID = 0

    @State var myAppsAd = myAppsAds.randomElement()

    @State private var adSize: CGSize = CGSize(width: 0, height: 60)

    var body: some View {
        if !deleteAds {
            Section() {
                VStack {
                    if !consent.canRequestAds {
                        myAppsAd
                            .id(colorSchemeID)
                    } else if let nativeAd = nativeAdManager.ad {
                        NativeAdRepresentable(nativeAd: nativeAd, size: $adSize)
                            .frame(height: adSize.height)
                            .id(colorSchemeID)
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
                .frame(minHeight: adSize.height)
                .task(id: consent.canRequestAds) {
                    if consent.canRequestAds {
                        nativeAdManager.loadAd()
                    }
                }
            } header: {
                HStack {
                    Text(LocalizedStringKey("ads"))
                    Spacer()
                    if adDeleteDisplay {
                        Button(action: {
                            ads.isDeleteAdsSheet = true
                        }) {
                            HStack(spacing:2) {
                                Image(systemName:"xmark")
                                Text(LocalizedStringKey("ads.delete"))
                                    .fontWeight(.semibold)
                            }
                            .font(.system(size:15))
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                    }
                }
            }
        }
    }
    func placeholderImage() -> UIImage? {
        let size = CGSize(width: 100, height: 100)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            UIColor.gray.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}

#endif
