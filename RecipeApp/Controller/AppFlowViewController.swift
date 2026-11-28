//
//  AppFlowViewController.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 18/10/2020.
//

import UIKit

/// Root container view controller that manages the top-level application flow.
final class AppFlowController: UIViewController {

    /// Starts the primary recipe navigation flow and embeds it as a child view controller.
    func start() {
        let flowController = RecipeFlowController()
        add(childViewController: flowController)
        flowController.start()
    }
}
