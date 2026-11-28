//
//  RecipeCell.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit
import RecipeAPI

/// Editorial card-style collection view cell rendering a large recipe hero image,
/// floating cuisine and cook-time badges, recipe title, and quick metadata.
final class RecipeCell: UICollectionViewCell {

    /// Outer shadow container providing card elevation.
    private lazy var shadowView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.08
        view.layer.shadowRadius = 10
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        return view
    }()

    /// Rounded card container holding the hero image and footer details.
    private(set) lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.clipsToBounds = true
        view.layer.cornerRadius = 16
        return view
    }()

    /// Large hero image view displaying the recipe photo.
    private(set) lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .tertiarySystemFill
        return imageView
    }()

    /// Floating pill badge displaying the recipe's cuisine or category.
    private(set) lazy var cuisineBadgeView: UIView = makeOverlayBadge(
        iconName: "fork.knife",
        label: cuisineBadgeLabel
    )

    private(set) lazy var cuisineBadgeLabel: UILabel = makeOverlayBadgeLabel()

    /// Floating pill badge displaying total cook/prep time.
    private(set) lazy var timeBadgeView: UIView = makeOverlayBadge(
        iconName: "clock.fill",
        label: timeBadgeLabel
    )

    private(set) lazy var timeBadgeLabel: UILabel = makeOverlayBadgeLabel()

    /// Footer region beneath the hero image containing title, subtitle, and disclosure indicator.
    private lazy var footerView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        return view
    }()

    /// Multi-line label displaying the recipe name.
    private(set) lazy var label: UILabel = {
        let label = UILabel()
        label.numberOfLines = 2
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.textColor = .label
        return label
    }()

    /// Secondary label displaying ingredient and step counts.
    private(set) lazy var subtitleLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 1
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        return label
    }()

    private lazy var textStackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [label, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = 4
        return stack
    }()

    private lazy var chevronImageView: UIImageView = {
        let config = UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold)
        let imageView = UIImageView(image: UIImage(systemName: "chevron.right", withConfiguration: config))
        imageView.tintColor = .tertiaryLabel
        imageView.contentMode = .scaleAspectFit
        imageView.setContentHuggingPriority(.required, for: .horizontal)
        imageView.setContentCompressionResistancePriority(.required, for: .horizontal)
        return imageView
    }()

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(
                withDuration: 0.2,
                delay: 0,
                options: [.beginFromCurrentState, .allowUserInteraction]
            ) {
                self.transform = self.isHighlighted
                    ? CGAffineTransform(scaleX: 0.98, y: 0.98)
                    : .identity
            }
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.addSubview(shadowView)
        shadowView.addSubview(containerView)
        containerView.addSubviews([imageView, cuisineBadgeView, timeBadgeView, footerView])
        footerView.addSubviews([textStackView, chevronImageView])

        cuisineBadgeView.isHidden = true
        timeBadgeView.isHidden = true

        setupConstraints()
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        transform = .identity
        imageView.image = nil
        label.text = nil
        subtitleLabel.text = nil
        subtitleLabel.isHidden = false
        cuisineBadgeLabel.text = nil
        cuisineBadgeView.isHidden = true
        timeBadgeLabel.text = nil
        timeBadgeView.isHidden = true
    }

    /// Populates the card's title, metadata subtitle, and floating badges from a ``Recipe``.
    ///
    /// - Parameter recipe: The recipe to display in this cell.
    func configure(with recipe: Recipe) {
        label.text = recipe.name

        if let cuisine = recipe.cuisineTitle {
            cuisineBadgeLabel.text = cuisine
            cuisineBadgeView.isHidden = false
        } else {
            cuisineBadgeView.isHidden = true
        }

        if let totalMinutes = recipe.totalTimeMinutes {
            timeBadgeLabel.text = "\(totalMinutes) min"
            timeBadgeView.isHidden = false
        } else {
            timeBadgeView.isHidden = true
        }

        var parts: [String] = []
        if !recipe.ingredients.isEmpty {
            let count = recipe.ingredients.count
            parts.append("\(count) \(count == 1 ? "ingredient" : "ingredients")")
        }
        if !recipe.steps.isEmpty {
            let count = recipe.steps.count
            parts.append("\(count) \(count == 1 ? "step" : "steps")")
        }

        if parts.isEmpty {
            subtitleLabel.text = nil
            subtitleLabel.isHidden = true
        } else {
            subtitleLabel.text = parts.joined(separator: " · ")
            subtitleLabel.isHidden = false
        }
    }

    // MARK: - Layout

    private func setupConstraints() {
        NSLayoutConstraint.activateAutoLayout([
            shadowView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            shadowView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            shadowView.topAnchor.constraint(equalTo: contentView.topAnchor),
            shadowView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            containerView.leadingAnchor.constraint(equalTo: shadowView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: shadowView.trailingAnchor),
            containerView.topAnchor.constraint(equalTo: shadowView.topAnchor),
            containerView.bottomAnchor.constraint(equalTo: shadowView.bottomAnchor),

            imageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: containerView.topAnchor),
            imageView.heightAnchor.constraint(equalToConstant: 172),

            cuisineBadgeView.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 12),
            cuisineBadgeView.leadingAnchor.constraint(equalTo: imageView.leadingAnchor, constant: 12),

            timeBadgeView.topAnchor.constraint(equalTo: imageView.topAnchor, constant: 12),
            timeBadgeView.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
            cuisineBadgeView.trailingAnchor.constraint(lessThanOrEqualTo: timeBadgeView.leadingAnchor, constant: -8),

            footerView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            footerView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            footerView.topAnchor.constraint(equalTo: imageView.bottomAnchor),
            footerView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),

            textStackView.leadingAnchor.constraint(equalTo: footerView.leadingAnchor, constant: 14),
            textStackView.trailingAnchor.constraint(equalTo: chevronImageView.leadingAnchor, constant: -10),
            textStackView.centerYAnchor.constraint(equalTo: footerView.centerYAnchor),

            chevronImageView.trailingAnchor.constraint(equalTo: footerView.trailingAnchor, constant: -14),
            chevronImageView.centerYAnchor.constraint(equalTo: footerView.centerYAnchor)
        ])
    }

    // MARK: - Badge Factories

    private func makeOverlayBadgeLabel() -> UILabel {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        label.textColor = .white
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }

    private func makeOverlayBadge(iconName: String, label: UILabel) -> UIView {
        let pill = UIView()
        pill.backgroundColor = UIColor.black.withAlphaComponent(0.62)
        pill.layer.cornerRadius = 12
        pill.clipsToBounds = true

        let config = UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        let icon = UIImageView(image: UIImage(systemName: iconName, withConfiguration: config))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        NSLayoutConstraint.activateAutoLayout([
            icon.widthAnchor.constraint(equalToConstant: 12),
            icon.heightAnchor.constraint(equalToConstant: 12)
        ])

        let stack = UIStackView(arrangedSubviews: [icon, label])
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 5, leading: 10, bottom: 5, trailing: 10)

        pill.addSubview(stack)
        NSLayoutConstraint.pin(view: stack, toEdgesOf: pill)
        return pill
    }
}
