//
//  UIColor+Extensions.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import UIKit

extension UIColor {
    /// Initializes an opaque color from a 6-character RGB hexadecimal string.
    ///
    /// Falls back to `.white` if the provided string is not a valid 6-digit hexadecimal value.
    ///
    /// - Parameter hex: A 6-digit hex color string, optionally prefixed with `#` (for example, `"#9E6BE0"`).
    convenience init(hex: String) {
        let cleanedHex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")

        guard cleanedHex.count == 6, let rgbValue = Int(cleanedHex, radix: 16) else {
            self.init(white: 1.0, alpha: 1.0)
            return
        }

        self.init(
            red: CGFloat((rgbValue >> 16) & 0xFF) / 255.0,
            green: CGFloat((rgbValue >> 8) & 0xFF) / 255.0,
            blue: CGFloat(rgbValue & 0xFF) / 255.0,
            alpha: 1.0
        )
    }
}
