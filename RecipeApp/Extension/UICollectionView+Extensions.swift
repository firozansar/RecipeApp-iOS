//
//  UICollectionView+Extensions.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

extension UICollectionView {

    /// Dequeues a strongly typed reusable cell whose reuse identifier matches its type name.
    ///
    /// - Parameter indexPath: The index path specifying the location of the cell.
    /// - Returns: A dequeued cell cast to `Cell`.
    func dequeue<Cell: UICollectionViewCell>(indexPath: IndexPath) -> Cell {
        // swiftlint:disable:next force_cast
        dequeueReusableCell(withReuseIdentifier: String(describing: Cell.self), for: indexPath) as! Cell
    }

    /// Registers a `UICollectionViewCell` subclass using its type name as the reuse identifier.
    ///
    /// - Parameter cellType: The cell class to register.
    func register(cellType: UICollectionViewCell.Type) {
        register(cellType, forCellWithReuseIdentifier: String(describing: cellType.self))
    }
}
