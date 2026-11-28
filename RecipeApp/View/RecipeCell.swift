//
//  RecipeCell.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

/// Collection view cell rendering a recipe thumbnail alongside its title.
final class RecipeCell: UICollectionViewCell {
    /// Rounded container holding the thumbnail image and title label.
    private(set) lazy var containerView: UIView = {
        let view = UIView()
        view.clipsToBounds = true
        view.layer.cornerRadius = 5
        return view
    }()

    /// Square image view displaying the recipe thumbnail.
    private(set) lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()

    /// Multi-line label displaying the recipe name.
    private(set) lazy var label: UILabel = {
        let label = UILabel()
        label.numberOfLines = 2
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.addSubview(containerView)
        containerView.addSubview(imageView)
        containerView.addSubview(label)

        setupConstraints()
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        label.text = nil
    }

    private func setupConstraints() {
        NSLayoutConstraint.activateAutoLayout([
            containerView.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 8),
            containerView.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -8),
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 1),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -1),

            imageView.leftAnchor.constraint(equalTo: containerView.leftAnchor, constant: 4),
            imageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 4),
            imageView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -4),
            imageView.widthAnchor.constraint(equalTo: imageView.heightAnchor, multiplier: 1),

            label.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            label.leftAnchor.constraint(equalTo: imageView.rightAnchor, constant: 8),
            label.rightAnchor.constraint(equalTo: containerView.rightAnchor, constant: -8)
        ])
    }
}
