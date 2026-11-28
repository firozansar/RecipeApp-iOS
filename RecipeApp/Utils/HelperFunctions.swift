//
//  HelperFunctions.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import Foundation
import RecipeAPI

/// Executes `work` immediately if already on the main thread, or dispatches it asynchronously to the main queue.
///
/// - Parameter work: The closure to execute on the main thread.
func guaranteeMainThread(_ work: @escaping @Sendable @MainActor () -> Void) {
    if Thread.isMainThread {
        MainActor.assumeIsolated(work)
    } else {
        DispatchQueue.main.async {
            MainActor.assumeIsolated(work)
        }
    }
}

/// View-ready representation of a `RecipeAPI.Ingredient` decoded across module boundaries.
struct RecipeIngredientInfo: Decodable, Equatable {
    let quantity: String
    let name: String
    let type: String

    /// Formatted ingredient text combining quantity and ingredient name.
    var displayText: String {
        let trimmedQuantity = quantity.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedQuantity.isEmpty {
            return trimmedName
        }
        return "\(trimmedQuantity) \(trimmedName)"
    }
}

extension Recipe {
    /// Decodes the recipe's ingredients into view-ready ``RecipeIngredientInfo`` entries.
    var decodedIngredients: [RecipeIngredientInfo] {
        guard !ingredients.isEmpty,
              let data = try? JSONEncoder().encode(ingredients),
              let decoded = try? JSONDecoder().decode([RecipeIngredientInfo].self, from: data) else {
            return []
        }
        return decoded
    }

    /// Primary cuisine or category inferred from the recipe's ingredients, if available.
    var cuisineTitle: String? {
        decodedIngredients
            .map { $0.type.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { !$0.isEmpty }
    }

    /// Combined preparation and cooking duration in minutes, or `nil` when no positive timers exist.
    var totalTimeMinutes: Int? {
        let total = timers.filter { $0 > 0 }.reduce(0, +)
        return total > 0 ? total : nil
    }
}
