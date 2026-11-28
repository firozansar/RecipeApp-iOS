//
//  SceneDelegate.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 13/10/2020.
//

import UIKit

/// Manages the application's primary window scene and bootstraps the root flow controller.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    /// The primary window associated with the active scene.
    var window: UIWindow?

    /// The root coordinator controller responsible for launching the app's UI flows.
    let appFlowController = AppFlowController()

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = appFlowController
        window.makeKeyAndVisible()
        self.window = window

        appFlowController.start()
    }

}
