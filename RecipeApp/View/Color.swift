//
//  Color.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

/// Semantic color palette used across RecipeApp views.
struct Color {
    /// Adaptive collection background color that responds to Light and Dark Mode.
    static let background = UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? .systemGroupedBackground
            : UIColor(hex: "#ecf0f1")
    }

    /// Primary brand accent color.
    static let main = UIColor(hex: "#9E6BE0")
}
