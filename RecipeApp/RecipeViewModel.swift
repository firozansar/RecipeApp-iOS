//
//  RecipeViewModel.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import Foundation
import RecipeAPI

/// View model that coordinates loading recipes from a `RecipeLoader` and notifies observers of state changes.
@MainActor
public final class RecipeViewModel {
    /// Closure signature invoked when a load attempt succeeds or fails.
    public typealias Observer = (() -> Void)

    private let recipeLoader: RecipeLoader

    /// Called on the main actor when recipes finish loading successfully.
    public var onLoadSuccess: Observer?

    /// Called on the main actor when loading recipes fails.
    public var onLoadFailure: Observer?

    /// The most recently loaded list of recipes.
    public private(set) var recipeList = RecipeList()

    /// Creates a view model backed by the given recipe loader.
    ///
    /// - Parameter recipeLoader: The `RecipeLoader` used to retrieve recipes.
    public init(recipeLoader: RecipeLoader) {
        self.recipeLoader = recipeLoader
    }

    /// Triggers an asynchronous load of recipes and notifies ``onLoadSuccess`` or ``onLoadFailure``.
    public func loadRecipes() {
        recipeLoader.load(completion: strongify(weak: self, closure: { strongSelf, result in
            switch result {
            case let .success(recipeList):
                guaranteeMainThread {
                    strongSelf.recipeList = recipeList
                    strongSelf.onLoadSuccess?()
                }
            case .failure:
                guaranteeMainThread {
                    strongSelf.onLoadFailure?()
                }
            }
        }))
    }
}
