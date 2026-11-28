//
//  RecipeCollectionViewController.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import UIKit
import RecipeAPI

/// Two-column collection view controller driven by ``RecipeViewModel`` and ``RecipeImageLoader``.
class RecipeCollectionViewController: UICollectionViewController {

    private var viewModel: RecipeViewModel?
    private var imageLoader: RecipeImageLoader?
    private let reuseIdentifier = "RecipeViewCell"

    /// Creates a collection view controller bound to a view model and image loader.
    ///
    /// - Parameters:
    ///   - viewModel: The view model responsible for loading and storing recipes.
    ///   - imageLoader: The image loader used to populate recipe thumbnails.
    public convenience init(viewModel: RecipeViewModel, imageLoader: RecipeImageLoader) {
        self.init(collectionViewLayout: UICollectionViewFlowLayout())
        self.viewModel = viewModel
        self.imageLoader = imageLoader
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        collectionView.register(RecipeViewCell.self, forCellWithReuseIdentifier: reuseIdentifier)
        collectionView.backgroundColor = .clear
        collectionView.contentInset = UIEdgeInsets(top: 23, left: 16, bottom: 10, right: 16)

        viewModel?.onLoadSuccess = strongify(weak: collectionView) { strongCollectionView in
            guaranteeMainThread {
                strongCollectionView.reloadData()
            }
        }
        viewModel?.onLoadFailure = strongify(weak: self) { strongSelf in
            guaranteeMainThread {
                strongSelf.showBasicAlert(
                    title: Constant.Text.alertTitle,
                    message: Constant.Text.alertMessage
                )
            }
        }
        viewModel?.loadRecipes()
    }

    // MARK: - UICollectionViewDataSource

    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }
}

extension RecipeCollectionViewController: UICollectionViewDelegateFlowLayout {
    override func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        viewModel?.recipeList.count ?? 0
    }

    override func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: reuseIdentifier,
            for: indexPath
        ) as! RecipeViewCell

        if let recipe = viewModel?.recipeList[indexPath.item] {
            cell.recipe = recipe
            if let imageView = cell.RecipeImage,
               let imageLoader,
               let url = URL(string: recipe.imageURL) {
                imageLoader.loadImage(from: url, into: imageView)
            }
        }
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let itemSize = (collectionView.frame.width - (collectionView.contentInset.left + collectionView.contentInset.right + 10)) / 2
        return CGSize(width: max(itemSize, 0), height: max(itemSize, 0))
    }
}
