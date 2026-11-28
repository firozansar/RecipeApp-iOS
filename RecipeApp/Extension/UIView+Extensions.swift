//
//  UIView+Extensions.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

extension UIView {

    /// Adds multiple subviews to the receiver in array order.
    ///
    /// - Parameter views: The subviews to add.
    func addSubviews(_ views: [UIView]) {
        views.forEach {
            addSubview($0)
        }
    }

    /// Applies a capsule-radius shape mask to the specified corners of the view.
    ///
    /// - Parameter corners: The corners to round.
    func round(corners: UIRectCorner) {
        let radius = bounds.size.height / 2
        let path = UIBezierPath(
            roundedRect: bounds,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )

        let maskLayer = CAShapeLayer()
        maskLayer.path = path.cgPath
        layer.mask = maskLayer
    }
}
