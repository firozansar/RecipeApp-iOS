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

    /// Creates a recipe flow controller with an optional custom `RecipeLoader`.
    ///
    /// - Parameter recipeLoader: The loader injected into ``HomeViewController``. Defaults to a
    ///   `RemoteRecipeLoader` configured with ``Constant/endpoint`` and ``AFHTTPClient``.
    init(
        recipeLoader: RecipeLoader = RemoteRecipeLoader(
            url: URL(safeString: Constant.endpoint),
            client: AFHTTPClient()
        )
    ) {
        self.recipeLoader = recipeLoader
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Initializes the flow by installing ``HomeViewController`` as the navigation root.
    func start() {
        let controller = HomeViewController(recipeLoader: recipeLoader)
        controller.select = { [weak self] recipe in
            self?.startDetail(recipe: recipe)
        }
        viewControllers = [controller]
    }

    private func startDetail(recipe: Recipe) {
        // Placeholder hook for presenting a recipe detail screen when implemented.
        _ = recipe
    }
}
