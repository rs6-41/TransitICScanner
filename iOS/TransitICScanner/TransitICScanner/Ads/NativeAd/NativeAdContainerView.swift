import GoogleMobileAds
import SwiftUI
import UIKit

final class NativeAdContainerView: NativeAdView {
    private let cardStack = UIStackView()
    private let contentStack = UIStackView()
    private let textStack = UIStackView()
    private let titleStack = UIStackView()
    private let headline = UILabel()
    private let body = UILabel()
    private let advertiser = UILabel()
    private let action = UIButton(type: .system)
    private let actionRow = UIStackView()
    private lazy var verticalTextWidth = textStack.widthAnchor.constraint(equalTo: contentStack.widthAnchor)
    private let icon = UIImageView()
    private let media = MediaView()
    private var mediaSizeConstraints: [NSLayoutConstraint] = []
    private var hasVideo = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }

    func fittingSize(for width: CGFloat) -> CGSize {
        let stacksMediaVertically = hasVideo && width < 340
        contentStack.axis = stacksMediaVertically ? .vertical : .horizontal
        contentStack.alignment = stacksMediaVertically ? .leading : .top
        verticalTextWidth.isActive = stacksMediaVertically

        let size = cardStack.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        return CGSize(width: width, height: ceil(size.height))
    }

    func configure(with ad: NativeAd) {
        guard nativeAd !== ad else { return }

        nativeAd = nil
        headline.text = ad.headline
        body.text = ad.body
        body.isHidden = ad.body?.isEmpty ?? true
        advertiser.text = ad.advertiser
        advertiser.isHidden = ad.advertiser?.isEmpty ?? true
        action.configuration?.title = ad.callToAction
        actionRow.isHidden = ad.callToAction?.isEmpty ?? true
        icon.image = ad.icon?.image
        icon.isHidden = icon.image == nil

        hasVideo = ad.mediaContent.hasVideoContent
        let hasMedia = hasVideo || ad.mediaContent.mainImage != nil
        NSLayoutConstraint.deactivate(mediaSizeConstraints)
        media.isHidden = !hasMedia
        media.mediaContent = hasMedia ? ad.mediaContent : nil
        if hasMedia {
            let side: CGFloat = hasVideo ? 120 : 64
            mediaSizeConstraints = [
                media.widthAnchor.constraint(equalToConstant: side),
                media.heightAnchor.constraint(equalToConstant: side),
            ]
            NSLayoutConstraint.activate(mediaSizeConstraints)
        }

        mediaView = hasMedia ? media : nil
        iconView = icon.isHidden ? nil : icon
        bodyView = body.isHidden ? nil : body
        advertiserView = advertiser.isHidden ? nil : advertiser
        callToActionView = actionRow.isHidden ? nil : action
        nativeAd = ad
    }

    private func setupView() {
        backgroundColor = .clear
        cardStack.axis = .vertical
        cardStack.spacing = 8
        cardStack.isLayoutMarginsRelativeArrangement = true
        cardStack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 8, leading: 10, bottom: 8, trailing: 10)
        contentStack.spacing = 10
        titleStack.spacing = 8
        titleStack.alignment = .top
        textStack.axis = .vertical
        textStack.spacing = 4

        let badge = UILabel()
        badge.text = localizedString("ads")
        badge.font = .preferredFont(forTextStyle: .caption2)
        badge.textColor = .label
        badge.backgroundColor = .tertiarySystemFill
        badge.textAlignment = .center
        badge.layer.cornerRadius = 5
        badge.clipsToBounds = true
        let header = UIView()
        header.addSubview(badge)
        badge.translatesAutoresizingMaskIntoConstraints = false

        configureLabel(headline, style: .subheadline, weight: .semibold)
        configureLabel(body, style: .footnote)
        configureLabel(advertiser, style: .caption1)
        advertiser.textColor = .secondaryLabel
        icon.contentMode = .scaleAspectFit
        icon.layer.cornerRadius = 8
        icon.clipsToBounds = true
        media.contentMode = .scaleAspectFit
        media.layer.cornerRadius = 8
        media.clipsToBounds = true

        var actionStyle = UIButton.Configuration.tinted()
        actionStyle.cornerStyle = .capsule
        actionStyle.baseBackgroundColor = UIColor(Color.accentColor)
        actionStyle.baseForegroundColor = .label
        actionStyle.contentInsets = NSDirectionalEdgeInsets(top: 5, leading: 12, bottom: 5, trailing: 12)
        action.configuration = actionStyle
        action.titleLabel?.numberOfLines = 0
        action.titleLabel?.lineBreakMode = .byWordWrapping
        action.isUserInteractionEnabled = false
        actionRow.addArrangedSubview(action)
        actionRow.addArrangedSubview(UIView())
        actionRow.alignment = .top
        textStack.addArrangedSubview(titleStack)
        textStack.addArrangedSubview(body)
        textStack.addArrangedSubview(advertiser)
        textStack.addArrangedSubview(actionRow)
        titleStack.addArrangedSubview(icon)
        titleStack.addArrangedSubview(headline)

        contentStack.addArrangedSubview(media)
        contentStack.addArrangedSubview(textStack)
        cardStack.addArrangedSubview(header)
        cardStack.addArrangedSubview(contentStack)
        addSubview(cardStack)
        cardStack.translatesAutoresizingMaskIntoConstraints = false

        let iconWidth = icon.widthAnchor.constraint(equalToConstant: 36)
        iconWidth.priority = .defaultHigh
        NSLayoutConstraint.activate([
            header.heightAnchor.constraint(greaterThanOrEqualToConstant: 22),
            badge.leftAnchor.constraint(equalTo: header.leftAnchor),
            badge.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            badge.heightAnchor.constraint(greaterThanOrEqualToConstant: 19),
            badge.widthAnchor.constraint(greaterThanOrEqualToConstant: 36),
            badge.rightAnchor.constraint(lessThanOrEqualTo: header.rightAnchor, constant: -32),
            iconWidth,
            icon.heightAnchor.constraint(equalToConstant: 36),
            cardStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            cardStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            cardStack.topAnchor.constraint(equalTo: topAnchor),
        ])
        headlineView = headline
    }

    private func configureLabel(_ label: UILabel, style: UIFont.TextStyle, weight: UIFont.Weight = .regular) {
        let pointSize = UIFontDescriptor.preferredFontDescriptor(withTextStyle: style).pointSize
        label.font = UIFontMetrics(forTextStyle: style).scaledFont(for: .systemFont(ofSize: pointSize, weight: weight))
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        label.lineBreakMode = .byCharWrapping
    }
}
