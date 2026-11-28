//
//  RemoteRecipeImageLoader.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import SDWebImage
import UIKit

/// Concrete ``RecipeImageLoader`` that downloads and caches recipe images using `SDWebImage`.
public final class RemoteRecipeImageLoader: RecipeImageLoader {
    private var placeholderImage: UIImage? {
        UIImage(named: Constant.placeholderImageName)
    }

    /// Creates a remote recipe image loader backed by `SDWebImage`.
    public init() {}

    /// Asynchronously fetches and caches an image from `url`, displaying a placeholder while loading.
    ///
    /// - Parameters:
    ///   - url: The remote URL of the recipe image.
    ///   - view: The destination `UIImageView`.
    @MainActor
    public func loadImage(from url: URL, into view: UIImageView) {
        view.sd_setImage(with: url, placeholderImage: placeholderImage, options: .highPriority)
    }
}
