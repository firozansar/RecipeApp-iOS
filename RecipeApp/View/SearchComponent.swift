//
//  SearchComponent.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 18/10/2020.
//

import UIKit
import RecipeAPI

/// Reusable search bar component wrapping `UISearchController` with debounced query handling.
@MainActor
final class SearchComponent: NSObject, UISearchResultsUpdating, UISearchBarDelegate {
    /// Recipe loader used to query recipes during search.
    let recipeLoader: RecipeLoader

    /// Managed search controller attached to a hosting view controller's navigation item.
    let searchController: UISearchController

    /// Results controller displaying matching recipes.
    let recipeListViewController = RecipeListViewController()

    /// Active search task, if any, cancelled when a new query is triggered.
    var task: URLSessionTask?

    private lazy var loadingIndicator: UIActivityIndicatorView = makeLoadingIndicator()

    /// Throttles search requests while the user is typing.
    let debouncer = Debouncer(delay: 2)

    /// Creates a search component backed by the given `RecipeLoader`.
    ///
    /// - Parameter recipeLoader: The recipe loader used to fulfill searches.
    required init(recipeLoader: RecipeLoader) {
        self.recipeLoader = recipeLoader
        self.searchController = UISearchController(searchResultsController: recipeListViewController)
        super.init()
        searchController.searchResultsUpdater = self
        searchController.searchBar.delegate = self
        searchController.hidesNavigationBarDuringPresentation = false
        searchController.searchBar.placeholder = "Search recipe"

        recipeListViewController.view.addSubview(loadingIndicator)
        NSLayoutConstraint.activateAutoLayout([
            loadingIndicator.centerXAnchor.constraint(equalTo: recipeListViewController.view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: recipeListViewController.view.centerYAnchor, constant: -100)
        ])
    }

    /// Attaches the search controller to `viewController`'s navigation item.
    ///
    /// - Parameter viewController: The view controller hosting the search bar.
    func add(to viewController: UIViewController) {
        viewController.navigationItem.searchController = searchController
        viewController.navigationItem.hidesSearchBarWhenScrolling = false
        viewController.definesPresentationContext = true
    }

    // MARK: - UISearchResultsUpdating

    func updateSearchResults(for searchController: UISearchController) {
        // Search execution is triggered via UISearchBarDelegate with debouncing.
    }

    // MARK: - UISearchBarDelegate

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        debouncer.schedule { [weak self] in
            self?.performSearch()
        }
    }

    // MARK: - Logic

    private func performSearch() {
        guard let text = searchController.searchBar.text, !text.isEmpty else {
            return
        }

        search(query: text)
    }

    private func search(query: String) {
        task?.cancel()
        loadingIndicator.startAnimating()
        let normalizedQuery = query.lowercased()
        recipeLoader.load(completion: strongify(weak: self, closure: { strongSelf, result in
            guaranteeMainThread {
                strongSelf.loadingIndicator.stopAnimating()
                switch result {
                case let .success(recipes):
                    let filtered = recipes.filter {
                        $0.name.lowercased().contains(normalizedQuery)
                    }
                    strongSelf.recipeListViewController.handle(recipes: filtered)
                case .failure:
                    strongSelf.recipeListViewController.handle(recipes: [])
                }
            }
        }))
    }

    // MARK: - Make

    private func makeLoadingIndicator() -> UIActivityIndicatorView {
        let view = UIActivityIndicatorView(style: .large)
        view.color = .secondaryLabel
        view.hidesWhenStopped = true
        return view
    }
}
