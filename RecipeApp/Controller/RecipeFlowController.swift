//
//  RecipeFlowController.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 18/10/2020.
//

import UIKit
import RecipeAPI

/// Navigation flow controller that coordinates the recipe list and detail screens.
final class RecipeFlowController: UINavigationController {
    private let recipeLoader: RecipeLoader
    private let imageLoader: RecipeImageLoader

    /// Creates a recipe flow controller with optional custom loaders.
    ///
    /// - Parameters:
    ///   - recipeLoader: The loader injected into ``HomeViewController``. Defaults to a
    ///     `RemoteRecipeLoader` configured with ``Constant/endpoint`` and ``AFHTTPClient``.
    ///   - imageLoader: The image loader injected into list and detail screens. Defaults to ``RemoteRecipeImageLoader``.
    init(
        recipeLoader: RecipeLoader = RemoteRecipeLoader(
            url: URL(safeString: Constant.endpoint),
            client: AFHTTPClient()
        ),
        imageLoader: RecipeImageLoader = RemoteRecipeImageLoader()
    ) {
        self.recipeLoader = recipeLoader
        self.imageLoader = imageLoader
        super.init(nibName: nil, bundle: nil)
        navigationBar.prefersLargeTitles = true
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Initializes the flow by installing ``HomeViewController`` as the navigation root.
    func start() {
        let controller = HomeViewController(recipeLoader: recipeLoader, imageLoader: imageLoader)
        controller.select = { [weak self] recipe in
            self?.startDetail(recipe: recipe)
        }
        viewControllers = [controller]
    }

    private func startDetail(recipe: Recipe) {
        let detailController = RecipeDetailViewController(recipe: recipe, imageLoader: imageLoader)
        pushViewController(detailController, animated: true)
    }
}
