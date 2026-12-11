import SwiftUI
import UIKit
#if !targetEnvironment(macCatalyst)
import GoogleMobileAds
#endif

struct NativeAdTextView: View {
    let text: String
    let font: Font
    let secondary: Bool

    init(
        text: String,
        font: Font = .body,
        secondary: Bool = false
    ) {
        self.text = text
        self.font = font
        self.secondary = secondary
    }
    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(secondary ? .secondary : .primary)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.leading)
            .allowsHitTesting(false)
    }
}

struct NativeAdIconView: View {
    let image: UIImage?
    let size: CGFloat

    init(
        image: UIImage?,
        size: CGFloat = 48
    ) {
        self.image = image
        self.size = size
    }
    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Color.clear
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .allowsHitTesting(false)
    }
}

struct NativeAdCallToActionView: View {
    let text: String

    init(
        text: String
    ) {
        self.text = text
    }
    var body: some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(.white)
            .padding(.vertical, 4)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.accentColor)
            )
    }
}

private struct NativeAdTextHostingView: View {
    let text: String
    let font: Font
    let secondary: Bool

    var body: some View {
        NativeAdTextView(
            text: text,
            font: font,
            secondary: secondary
        )
    }
}

private struct NativeAdIconHostingView: View {
    let image: UIImage?
    let size: CGFloat

    var body: some View {
        NativeAdIconView(
            image: image,
            size: size
        )
    }
}

private struct NativeAdCallToActionHostingView: View {
    let text: String

    var body: some View {
        NativeAdCallToActionView(
            text: text
        )
    }
}

final class NativeAdContainerView: NativeAdView {

    var onSizeChanged: ((CGSize) -> Void)?
    private let contentStack = UIStackView()
    private let textStack = UIStackView()
    private var assetHostingControllers: [UIViewController] = []
    private var lastReportedSize: CGSize = .zero
    private var configuredAd: NativeAd?
    private var sideViewHeight: CGFloat = 0
    private var hasSideView = false
    private let stackSpacing: CGFloat = 8
    private let headerHeight: CGFloat = 24
    private let iconSize: CGFloat = 40
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    private func setupView() {
        backgroundColor = .clear
        contentStack.axis = .horizontal
        contentStack.alignment = .center
        contentStack.distribution = .fill
        contentStack.spacing = stackSpacing
        textStack.axis = .vertical
        textStack.alignment = .fill
        textStack.distribution = .fill
        textStack.spacing = 4
        let attributionBadge = UILabel()
        attributionBadge.text = localizedString("ads")
        attributionBadge.font = .preferredFont(forTextStyle: .caption2)
        attributionBadge.textColor = .label
        attributionBadge.backgroundColor = .secondarySystemFill
        attributionBadge.textAlignment = .center
        attributionBadge.layer.cornerRadius = 4
        attributionBadge.clipsToBounds = true
        attributionBadge.translatesAutoresizingMaskIntoConstraints = false
        addSubview(attributionBadge)
        addSubview(contentStack)
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            contentStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            attributionBadge.topAnchor.constraint(equalTo: topAnchor),
            attributionBadge.leftAnchor.constraint(equalTo: leftAnchor),
            attributionBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 32),
            attributionBadge.heightAnchor.constraint(equalToConstant: 20),
            contentStack.topAnchor.constraint(equalTo: topAnchor, constant: headerHeight),
        ])
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        updateReportedSize()
    }
    private func updateReportedSize() {
        let width = bounds.width
        guard width > 0 else {
            return
        }
        let textWidth: CGFloat
        if hasSideView {
            textWidth = max(
                0,
                width - sideViewHeight - stackSpacing
            )
        } else {
            textWidth = width
        }
        let textSize = textStack.systemLayoutSizeFitting(
            CGSize(
                width: textWidth,
                height: UIView.layoutFittingCompressedSize.height
            ),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        let textHeight = ceil(textSize.height)
        let requiredHeight = ceil(
            max(
                sideViewHeight,
                textHeight
            ) + headerHeight
        )
        guard requiredHeight > 0 else {
            return
        }
        let newSize = CGSize(
            width: width,
            height: requiredHeight
        )
        guard abs(newSize.width - lastReportedSize.width) > 0.5 || abs(newSize.height - lastReportedSize.height) > 0.5
        else {
            return
        }
        lastReportedSize = newSize
        let callback = onSizeChanged
        DispatchQueue.main.async {
            callback?(newSize)
        }
    }
    func configure(with nativeAd: NativeAd) {
        guard configuredAd !== nativeAd else {
            return
        }
        clearAdViews()
        configuredAd = nativeAd
        let headlineController = UIHostingController(
            rootView: NativeAdTextHostingView(
                text: nativeAd.headline ?? "",
                font: .system(size: 12),
                secondary: false
            )
        )
        assetHostingControllers.append(headlineController)
        headlineController.sizingOptions = .intrinsicContentSize
        let headlineView = headlineController.view!
        headlineView.backgroundColor = .clear
        headlineView.isUserInteractionEnabled = false
        headlineView.translatesAutoresizingMaskIntoConstraints = false
        let headlineStack = UIStackView(arrangedSubviews: [headlineView])
        headlineStack.alignment = .top
        headlineStack.spacing = 4
        textStack.addArrangedSubview(headlineStack)
        self.headlineView = headlineView
        if let body = nativeAd.body,
            !body.isEmpty
        {
            let bodyController = UIHostingController(
                rootView: NativeAdTextHostingView(
                    text: body,
                    font: .system(size: 11),
                    secondary: true
                )
            )
            assetHostingControllers.append(bodyController)
            bodyController.sizingOptions = .intrinsicContentSize
            let bodyView = bodyController.view!
            bodyView.backgroundColor = .clear
            bodyView.isUserInteractionEnabled = false
            bodyView.translatesAutoresizingMaskIntoConstraints = false
            textStack.addArrangedSubview(bodyView)
            self.bodyView = bodyView
        }
        if let advertiser = nativeAd.advertiser,
            !advertiser.isEmpty
        {
            let advertiserController = UIHostingController(
                rootView: NativeAdTextHostingView(
                    text: advertiser,
                    font: .system(size: 10),
                    secondary: true
                )
            )
            assetHostingControllers.append(advertiserController)
            advertiserController.sizingOptions = .intrinsicContentSize
            let advertiserView = advertiserController.view!
            advertiserView.backgroundColor = .clear
            advertiserView.isUserInteractionEnabled = false
            advertiserView.translatesAutoresizingMaskIntoConstraints = false
            textStack.addArrangedSubview(advertiserView)
            self.advertiserView = advertiserView
        }
        if let callToAction = nativeAd.callToAction,
            !callToAction.isEmpty
        {
            let ctaController = UIHostingController(
                rootView: NativeAdCallToActionHostingView(
                    text: callToAction
                )
            )
            assetHostingControllers.append(ctaController)
            ctaController.sizingOptions = .intrinsicContentSize
            let ctaView = ctaController.view!
            ctaView.backgroundColor = .clear
            ctaView.isUserInteractionEnabled = false
            ctaView.translatesAutoresizingMaskIntoConstraints = false
            textStack.addArrangedSubview(ctaView)
            self.callToActionView = ctaView
        }
        let hasMedia =
            nativeAd.mediaContent.hasVideoContent || nativeAd.mediaContent.mainImage != nil
        if hasMedia {
            let mediaSize: CGFloat = nativeAd.mediaContent.hasVideoContent ? 120 : 64
            let mediaView = MediaView()
            mediaView.translatesAutoresizingMaskIntoConstraints = false
            mediaView.contentMode = .scaleAspectFit
            mediaView.clipsToBounds = true
            mediaView.layer.cornerRadius = 8
            mediaView.mediaContent = nativeAd.mediaContent
            contentStack.addArrangedSubview(mediaView)
            NSLayoutConstraint.activate([
                mediaView.widthAnchor.constraint(equalToConstant: mediaSize),
                mediaView.heightAnchor.constraint(equalToConstant: mediaSize),
            ])
            self.mediaView = mediaView
            sideViewHeight = mediaSize
            hasSideView = true
        }
        if let icon = nativeAd.icon?.image {
            let iconController = UIHostingController(
                rootView: NativeAdIconHostingView(
                    image: icon,
                    size: iconSize
                )
            )
            assetHostingControllers.append(iconController)
            let iconView = iconController.view!
            iconView.backgroundColor = .clear
            iconView.isUserInteractionEnabled = false
            iconView.translatesAutoresizingMaskIntoConstraints = false
            if hasMedia {
                headlineStack.insertArrangedSubview(iconView, at: 0)
            } else {
                contentStack.addArrangedSubview(iconView)
                sideViewHeight = iconSize
                hasSideView = true
            }
            NSLayoutConstraint.activate([
                iconView.widthAnchor.constraint(equalToConstant: iconSize),
                iconView.heightAnchor.constraint(equalToConstant: iconSize),
            ])
            self.iconView = iconView
        }
        textStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.addArrangedSubview(textStack)
        self.nativeAd = nativeAd
        setNeedsLayout()
        layoutIfNeeded()
        updateReportedSize()
    }
    private func clearAdViews() {
        nativeAd = nil
        headlineView = nil
        bodyView = nil
        advertiserView = nil
        iconView = nil
        mediaView = nil
        callToActionView = nil
        for controller in assetHostingControllers {
            controller.view.removeFromSuperview()
            controller.removeFromParent()
        }
        assetHostingControllers.removeAll()
        while let view = contentStack.arrangedSubviews.first {
            contentStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        while let view = textStack.arrangedSubviews.first {
            textStack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        sideViewHeight = 0
        hasSideView = false
        lastReportedSize = .zero
    }

}
