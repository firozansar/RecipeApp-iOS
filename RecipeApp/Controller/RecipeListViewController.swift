//
//  RecipeListViewController.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 18/10/2020.
//

import UIKit
import RecipeAPI

/// Displays a vertical collection of recipes along with an empty-state overlay when no recipes are available.
class RecipeListViewController: UIViewController {
    /// The underlying collection view managed by this controller.
    private(set) var collectionView: UICollectionView!

    /// Generic collection view data source and delegate adapter for `Recipe` items.
    let adapter = Adapter<Recipe, RecipeCell>()

    /// Loader responsible for fetching recipe thumbnail images.
    let imageLoader: RecipeImageLoader

    private let emptyView = EmptyView(text: "No recipes found!")

    /// Creates a recipe list controller with the specified image loader.
    ///
    /// - Parameter imageLoader: The image loader used to populate cell thumbnails.
    init(imageLoader: RecipeImageLoader = RemoteRecipeImageLoader()) {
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

        setup()
    }

    private func setup() {
        view.backgroundColor = .systemBackground

        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 12, left: 0, bottom: 24, right: 0)

        adapter.cellHeight = 264

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.dataSource = adapter
        collectionView.delegate = adapter
        collectionView.register(cellType: RecipeCell.self)
        collectionView.backgroundColor = Color.background
        collectionView.alwaysBounceVertical = true

        adapter.configure = { [weak self] recipe, cell in
            cell.configure(with: recipe)
            if let imageLoader = self?.imageLoader, let url = URL(string: recipe.imageURL) {
                cell.imageView.setImage(recipeImageLoader: imageLoader, url: url)
            }
        }

        view.addSubview(collectionView)
        NSLayoutConstraint.pin(view: collectionView, toEdgesOf: view)

        view.addSubview(emptyView)
        NSLayoutConstraint.pin(view: emptyView, toEdgesOf: view)
        emptyView.alpha = 0
    }

    /// Updates the displayed recipes and toggles the empty-state view when the list is empty.
    ///
    /// - Parameter recipes: The recipes to display.
    func handle(recipes: [Recipe]) {
        adapter.items = recipes
        collectionView?.reloadData()

        UIView.animate(withDuration: 0.25) {
            self.emptyView.alpha = recipes.isEmpty ? 1 : 0
        }
    }
}
