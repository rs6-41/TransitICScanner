import GoogleMobileAds
import SwiftUI

struct NativeAdRepresentable: UIViewRepresentable {
    let nativeAd: NativeAd

    func makeUIView(context: Context) -> NativeAdContainerView {
        let view = NativeAdContainerView()
        view.configure(with: nativeAd)
        return view
    }

    func updateUIView(_ uiView: NativeAdContainerView, context: Context) {
        uiView.configure(with: nativeAd)
    }

    func sizeThatFits(
        _ proposal: ProposedViewSize,
        uiView: NativeAdContainerView,
        context: Context
    ) -> CGSize? {
        guard let width = proposal.width, width > 0, width.isFinite else { return nil }
        return uiView.fittingSize(for: width)
    }
}
