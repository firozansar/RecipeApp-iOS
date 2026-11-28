//
//  URL+Extension.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import Foundation

extension URL {
    /// Creates a non-optional `URL` from a known-valid static string, trapping with a diagnostic message if invalid.
    ///
    /// - Parameter string: A valid URL string literal or constant.
    public init(safeString string: String) {
        guard let instance = URL(string: string) else {
            fatalError("Unconstructable URL: \(string)")
        }
        self = instance
    }
}
