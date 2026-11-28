//
//  UIImageView+Extensions.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

extension UIImageView {
    /// Loads a remote image into this image view using the supplied ``RecipeImageLoader``.
    ///
    /// - Parameters:
    ///   - recipeImageLoader: The image loader responsible for fetching and assigning the image.
    ///   - url: The remote URL of the image to load.
    func setImage(recipeImageLoader: RecipeImageLoader, url: URL) {
        recipeImageLoader.loadImage(from: url, into: self)
    }
}
