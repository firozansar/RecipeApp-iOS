//
//  RecipeDetailViewController.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 28/11/2026.
//

import UIKit
import RecipeAPI

/// Displays full details for a selected ``Recipe``, including its photo, timing summary,
/// ingredients list, and numbered preparation instructions.
final class RecipeDetailViewController: UIViewController {

    /// Decodable mirror of `RecipeAPI.Ingredient` used to read ingredient fields across module boundaries.
    private struct DecodedIngredient: Decodable {
        let quantity: String
        let name: String
        let type: String

        var displayText: String {
            let trimmedQuantity = quantity.trimmingCharacters(in: .whitespacesAndNewlines)
            let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmedQuantity.isEmpty {
                return trimmedName
            }
            return "\(trimmedQuantity) \(trimmedName)"
        }
    }

    /// The recipe displayed by this detail controller.
    let recipe: Recipe

    /// Loader responsible for fetching the hero recipe image.
    let imageLoader: RecipeImageLoader

    private(set) lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()

    private(set) lazy var contentStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 32, trailing: 16)
        return stack
    }()

    private(set) lazy var heroImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 14
        imageView.backgroundColor = .secondarySystemGroupedBackground
        imageView.image = UIImage(named: Constant.placeholderImageName)
        return imageView
    }()

    private(set) lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .title2).bold()
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()

    private(set) lazy var metadataStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        stack.distribution = .fill
        return stack
    }()

    private(set) lazy var ingredientsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        return stack
    }()

    private(set) lazy var stepsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        return stack
    }()

    // MARK: - Init

    /// Creates a detail view controller for the given recipe.
    ///
    /// - Parameters:
    ///   - recipe: The recipe whose details should be displayed.
    ///   - imageLoader: The loader used to fetch the hero image. Defaults to ``RemoteRecipeImageLoader``.
    init(recipe: Recipe, imageLoader: RecipeImageLoader = RemoteRecipeImageLoader()) {
        self.recipe = recipe
        self.imageLoader = imageLoader
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupLayout()
        configure(with: recipe)
    }

    // MARK: - Setup

    private func setupLayout() {
        view.backgroundColor = Color.background
        navigationItem.largeTitleDisplayMode = .never

        view.addSubview(scrollView)
        NSLayoutConstraint.pin(view: scrollView, toEdgesOf: view)

        scrollView.addSubview(contentStackView)
        NSLayoutConstraint.activateAutoLayout([
            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentStackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])

        NSLayoutConstraint.activateAutoLayout([
            heroImageView.heightAnchor.constraint(equalTo: heroImageView.widthAnchor, multiplier: 0.65)
        ])

        contentStackView.addArrangedSubview(heroImageView)
        contentStackView.addArrangedSubview(titleLabel)
    }

    private func configure(with recipe: Recipe) {
        title = recipe.name
        titleLabel.text = recipe.name

        if let url = URL(string: recipe.imageURL), !recipe.imageURL.isEmpty {
            heroImageView.setImage(recipeImageLoader: imageLoader, url: url)
        }

        let decodedIngredients = decodeIngredients(recipe.ingredients)
        configureMetadata(ingredients: decodedIngredients, timers: recipe.timers)
        configureIngredientsSection(decodedIngredients)
        configureStepsSection(recipe.steps)
    }

    private func configureMetadata(ingredients: [DecodedIngredient], timers: [Int]) {
        var badges: [UIView] = []

        if let cuisine = ingredients.first(where: { !$0.type.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })?.type {
            badges.append(makeBadge(text: cuisine, systemImage: "fork.knife"))
        }

        let positiveTimers = timers.filter { $0 > 0 }
        if positiveTimers.count == 2 {
            badges.append(makeBadge(text: "Prep \(positiveTimers[0])m", systemImage: "clock"))
            badges.append(makeBadge(text: "Cook \(positiveTimers[1])m", systemImage: "flame"))
        } else if !positiveTimers.isEmpty {
            let totalMinutes = positiveTimers.reduce(0, +)
            badges.append(makeBadge(text: "\(totalMinutes) min", systemImage: "clock"))
        }

        if !badges.isEmpty {
            let spacer = UIView()
            spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
            badges.forEach { metadataStackView.addArrangedSubview($0) }
            metadataStackView.addArrangedSubview(spacer)
            contentStackView.addArrangedSubview(metadataStackView)
        }
    }

    private func configureIngredientsSection(_ ingredients: [DecodedIngredient]) {
        guard !ingredients.isEmpty else { return }

        for ingredient in ingredients where !ingredient.displayText.isEmpty {
            ingredientsStackView.addArrangedSubview(makeIngredientRow(text: ingredient.displayText))
        }

        guard !ingredientsStackView.arrangedSubviews.isEmpty else { return }
        contentStackView.addArrangedSubview(
            makeSectionCard(title: "Ingredients", contentView: ingredientsStackView)
        )
    }

    private func configureStepsSection(_ steps: [String]) {
        let nonEmptySteps = steps
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !nonEmptySteps.isEmpty else { return }

        for (index, step) in nonEmptySteps.enumerated() {
            stepsStackView.addArrangedSubview(makeStepRow(number: index + 1, text: step))
        }

        contentStackView.addArrangedSubview(
            makeSectionCard(title: "Instructions", contentView: stepsStackView)
        )
    }

    // MARK: - View Factories

    private func makeSectionCard(title: String, contentView: UIView) -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 14

        let headerLabel = UILabel()
        headerLabel.text = title
        headerLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        headerLabel.textColor = .label

        let stack = UIStackView(arrangedSubviews: [headerLabel, contentView])
        stack.axis = .vertical
        stack.spacing = 12
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)

        card.addSubview(stack)
        NSLayoutConstraint.pin(view: stack, toEdgesOf: card)
        return card
    }

    private func makeBadge(text: String, systemImage: String) -> UIView {
        let container = UIView()
        container.backgroundColor = Color.main.withAlphaComponent(0.14)
        container.layer.cornerRadius = 12

        let icon = UIImageView(image: UIImage(systemName: systemImage))
        icon.tintColor = Color.main
        icon.contentMode = .scaleAspectFit
        NSLayoutConstraint.activateAutoLayout([
            icon.widthAnchor.constraint(equalToConstant: 14),
            icon.heightAnchor.constraint(equalToConstant: 14)
        ])

        let label = UILabel()
        label.text = text
        label.font = UIFont.preferredFont(forTextStyle: .caption1).bold()
        label.textColor = Color.main
        label.setContentCompressionResistancePriority(.required, for: .horizontal)

        let stack = UIStackView(arrangedSubviews: [icon, label])
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10)

        container.addSubview(stack)
        NSLayoutConstraint.pin(view: stack, toEdgesOf: container)
        return container
    }

    private func makeIngredientRow(text: String) -> UIView {
        let bullet = UIView()
        bullet.backgroundColor = Color.main
        bullet.layer.cornerRadius = 3.5
        NSLayoutConstraint.activateAutoLayout([
            bullet.widthAnchor.constraint(equalToConstant: 7),
            bullet.heightAnchor.constraint(equalToConstant: 7)
        ])

        let bulletContainer = UIView()
        bulletContainer.addSubview(bullet)
        NSLayoutConstraint.activateAutoLayout([
            bullet.topAnchor.constraint(equalTo: bulletContainer.topAnchor, constant: 7),
            bullet.leadingAnchor.constraint(equalTo: bulletContainer.leadingAnchor),
            bullet.trailingAnchor.constraint(equalTo: bulletContainer.trailingAnchor),
            bullet.bottomAnchor.constraint(lessThanOrEqualTo: bulletContainer.bottomAnchor)
        ])

        let label = UILabel()
        label.text = text
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.textColor = .label
        label.numberOfLines = 0

        let row = UIStackView(arrangedSubviews: [bulletContainer, label])
        row.axis = .horizontal
        row.spacing = 10
        row.alignment = .top
        return row
    }

    private func makeStepRow(number: Int, text: String) -> UIView {
        let numberLabel = UILabel()
        numberLabel.text = "\(number)"
        numberLabel.font = UIFont.preferredFont(forTextStyle: .caption1).bold()
        numberLabel.textColor = .white
        numberLabel.textAlignment = .center
        numberLabel.backgroundColor = Color.main
        numberLabel.layer.cornerRadius = 12
        numberLabel.clipsToBounds = true
        NSLayoutConstraint.activateAutoLayout([
            numberLabel.widthAnchor.constraint(equalToConstant: 24),
            numberLabel.heightAnchor.constraint(equalToConstant: 24)
        ])

        let textLabel = UILabel()
        textLabel.text = text
        textLabel.font = UIFont.preferredFont(forTextStyle: .body)
        textLabel.textColor = .label
        textLabel.numberOfLines = 0

        let row = UIStackView(arrangedSubviews: [numberLabel, textLabel])
        row.axis = .horizontal
        row.spacing = 12
        row.alignment = .top
        return row
    }

    // MARK: - Helpers

    private func decodeIngredients(_ ingredients: [Ingredient]) -> [DecodedIngredient] {
        guard !ingredients.isEmpty,
              let data = try? JSONEncoder().encode(ingredients),
              let decoded = try? JSONDecoder().decode([DecodedIngredient].self, from: data) else {
            return []
        }
        return decoded
    }
}

private extension UIFont {
    func bold() -> UIFont {
        guard let descriptor = fontDescriptor.withSymbolicTraits(.traitBold) else {
            return self
        }
        return UIFont(descriptor: descriptor, size: 0)
    }
}
