//
//  HomeViewController.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 18/10/2020.
//

import UIKit
import RecipeAPI

/// Primary screen displaying the fetched recipe catalog with pull-to-refresh and search integration.
class HomeViewController: UIViewController {

    /// Closure signature invoked when a data load succeeds or fails.
    typealias Observer = (() -> Void)

    /// Called on the main actor after recipes load successfully.
    var onLoadSuccess: Observer?

    /// Called on the main actor if recipe loading fails.
    var onLoadFailure: Observer?

    /// Called when the user selects a recipe from the list or search results.
    var select: ((Recipe) -> Void)?

    private let refreshControl = UIRefreshControl()
    private let recipeLoader: RecipeLoader
    private let searchComponent: SearchComponent
    private let recipeListViewController: RecipeListViewController

    // MARK: - Init

    /// Creates a home view controller backed by the provided `RecipeLoader`.
    ///
    /// - Parameters:
    ///   - recipeLoader: The loader used to fetch recipes from the API.
    ///   - imageLoader: The loader used to fetch recipe images. Defaults to ``RemoteRecipeImageLoader``.
    required init(
        recipeLoader: RecipeLoader,
        imageLoader: RecipeImageLoader = RemoteRecipeImageLoader()
    ) {
        self.recipeLoader = recipeLoader
        self.recipeListViewController = RecipeListViewController(imageLoader: imageLoader)
        self.searchComponent = SearchComponent(recipeLoader: recipeLoader)
        super.init(nibName: nil, bundle: nil)
        self.title = "Recipes"
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - View Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setup()
        setupSearch()
        loadData()
    }

    // MARK: - Setup

    private func setup() {
        navigationItem.largeTitleDisplayMode = .always
        recipeListViewController.adapter.select = { [weak self] recipe in
            self?.select?(recipe)
        }
        add(childViewController: recipeListViewController)
        recipeListViewController.collectionView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refresh), for: .valueChanged)
    }

    private func setupSearch() {
        searchComponent.add(to: self)
        searchComponent.recipeListViewController.adapter.select = { [weak self] recipe in
            self?.select?(recipe)
        }
    }

    // MARK: - Action

    @objc private func refresh() {
        loadData()
    }

    // MARK: - Data

    /// Requests the latest recipes from `recipeLoader` and updates the list UI.
    func loadData() {
        refreshControl.beginRefreshing()
        recipeLoader.load(completion: strongify(weak: self, closure: { strongSelf, result in
            switch result {
            case let .success(recipes):
                guaranteeMainThread {
                    strongSelf.recipeListViewController.handle(recipes: recipes)
                    strongSelf.refreshControl.endRefreshing()
                    strongSelf.onLoadSuccess?()
                }
            case .failure:
                guaranteeMainThread {
                    if strongSelf.recipeListViewController.adapter.items.isEmpty {
                        strongSelf.recipeListViewController.handle(recipes: [])
                    }
                    strongSelf.refreshControl.endRefreshing()
                    strongSelf.onLoadFailure?()
                }
            }
        }))
    }
}
