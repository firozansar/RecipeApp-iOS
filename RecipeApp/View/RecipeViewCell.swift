//
//  RecipeViewCell.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import UIKit
import RecipeAPI

/// Storyboard-backed collection view cell used by ``RecipeCollectionViewController``.
class RecipeViewCell: UICollectionViewCell {

    /// Image view displaying the recipe photo.
    @IBOutlet weak var RecipeImage: UIImageView!

    /// Label displaying the recipe title.
    @IBOutlet weak var RecipeLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
    }

    /// The recipe model currently bound to the cell.
    var recipe: Recipe? {
        didSet {
            if let recipe {
                RecipeLabel?.text = recipe.name
            }
        }
    }
}
