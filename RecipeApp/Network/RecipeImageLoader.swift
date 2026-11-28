//
//  RecipeImageLoader.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import UIKit

/// Abstraction for loading remote recipe images into a `UIImageView`.
public protocol RecipeImageLoader {
    /// Loads the image at `url` and displays it in `view`.
    ///
    /// - Parameters:
    ///   - url: The remote URL of the image to load.
    ///   - view: The destination `UIImageView` that receives the loaded image or placeholder.
    @MainActor
    func loadImage(from url: URL, into view: UIImageView)
}
