//
//  NSLayoutConstraint.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

extension NSLayoutConstraint {
    /// Disables autoresizing mask translation for each constraint's first view and activates all constraints.
    ///
    /// - Parameter constraints: The Auto Layout constraints to activate.
    @MainActor
    static func activateAutoLayout(_ constraints: [NSLayoutConstraint]) {
        constraints.forEach {
            ($0.firstItem as? UIView)?.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate(constraints)
    }

    /// Pins all four edges of `view` directly to the corresponding edges of `anotherView`.
    ///
    /// - Parameters:
    ///   - view: The child view to constrain.
    ///   - anotherView: The reference container view whose edges are matched.
    @MainActor
    static func pin(view: UIView, toEdgesOf anotherView: UIView) {
        activateAutoLayout([
            view.topAnchor.constraint(equalTo: anotherView.topAnchor),
            view.leftAnchor.constraint(equalTo: anotherView.leftAnchor),
            view.rightAnchor.constraint(equalTo: anotherView.rightAnchor),
            view.bottomAnchor.constraint(equalTo: anotherView.bottomAnchor)
        ])
    }
}
