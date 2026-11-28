//
//  EmptyView.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

/// Placeholder view displayed when a recipe list contains no items.
final class EmptyView: UIView {
    private lazy var imageView: UIImageView = makeImageView()
    private lazy var label: UILabel = makeLabel()

    /// Creates an empty-state view displaying the given message.
    ///
    /// - Parameter text: The descriptive text shown beneath the illustration.
    required init(text: String) {
        super.init(frame: .zero)

        isUserInteractionEnabled = false
        addSubviews([imageView, label])
        label.text = text
        setupConstraints()
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupConstraints() {
        NSLayoutConstraint.activateAutoLayout([
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -50),
            imageView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.4),
            imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor, multiplier: 1),

            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 10)
        ])
    }

    // MARK: - Make

    private func makeImageView() -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.image = UIImage(named: "notFound")
        return imageView
    }

    private func makeLabel() -> UILabel {
        let label = UILabel()
        label.textAlignment = .center
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.textColor = .secondaryLabel
        return label
    }
}
