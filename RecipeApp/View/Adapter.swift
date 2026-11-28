//
//  Adapter.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

/// Generic `UICollectionView` data source and flow layout delegate for single-section lists.
final class Adapter<T, Cell: UICollectionViewCell>: NSObject,
    UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    /// The items rendered by the collection view.
    var items: [T] = []

    /// Closure invoked to configure a dequeued cell for a given item.
    var configure: ((T, Cell) -> Void)?

    /// Closure invoked when the user taps an item.
    var select: ((T) -> Void)?

    /// Fixed row height applied to each full-width cell.
    var cellHeight: CGFloat = 60

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        items.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let item = items[indexPath.item]
        let cell: Cell = collectionView.dequeue(indexPath: indexPath)
        configure?(item, cell)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = items[indexPath.item]
        select?(item)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        CGSize(width: collectionView.frame.size.width, height: cellHeight)
    }
}
