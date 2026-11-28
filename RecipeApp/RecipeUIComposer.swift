//
//  RecipeUIComposer.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import UIKit
import RecipeAPI

/// Composes recipe view controllers with their view models, data loaders, and image loaders.
@MainActor
public final class RecipeUIComposer {
    private init() {}

    /// Creates a ``RecipeCollectionViewController`` configured with default networking and image loading.
    ///
    /// - Parameter url: The remote endpoint URL used to fetch recipes.
    /// - Returns: A composed ``RecipeCollectionViewController`` ready for presentation.
    static func composeRecipeCollectionViewControllerWith(loaderURL url: URL) -> RecipeCollectionViewController {
        let client = AFHTTPClient()
        let recipeLoader = RemoteRecipeLoader(url: url, client: client)
        let imageLoader = RemoteRecipeImageLoader()
        return collectionComposedWith(recipeLoader: recipeLoader, imageLoader: imageLoader)
    }

    /// Creates a ``RecipeCollectionViewController`` with injected loader dependencies.
    ///
    /// - Parameters:
    ///   - recipeLoader: The loader responsible for retrieving recipe data.
    ///   - imageLoader: The loader responsible for fetching recipe thumbnail images.
    /// - Returns: A composed ``RecipeCollectionViewController``.
    static func collectionComposedWith(
        recipeLoader: RecipeLoader,
        imageLoader: RecipeImageLoader
    ) -> RecipeCollectionViewController {
        let recipeViewModel = RecipeViewModel(recipeLoader: recipeLoader)
        let recipeListViewController = RecipeCollectionViewController(
            viewModel: recipeViewModel,
            imageLoader: imageLoader
        )
        return recipeListViewController
    }
}
