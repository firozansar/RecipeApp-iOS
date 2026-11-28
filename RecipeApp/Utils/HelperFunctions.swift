//
//  HelperFunctions.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import Foundation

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
