//
//  UIViewController+Extension.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

extension UIViewController {
    /// Embeds `childViewController` as a child and pins its view to fill the receiver's bounds.
    ///
    /// - Parameter childViewController: The child view controller to attach.
    func add(childViewController: UIViewController) {
        addChild(childViewController)
        childViewController.view.frame = view.bounds
        childViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(childViewController.view)
        childViewController.didMove(toParent: self)
    }
}
