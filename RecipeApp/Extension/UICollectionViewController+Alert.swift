//
//  UICollectionViewController+Alert.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import UIKit

extension UICollectionViewController {
    /// Presents a basic single-button modal alert with the given title and message.
    ///
    /// - Parameters:
    ///   - title: The alert title displayed at the top of the dialog.
    ///   - message: The descriptive body text shown in the alert.
    func showBasicAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: Constant.Text.alertOKAction, style: .default, handler: nil))
        present(alert, animated: true)
    }
}
