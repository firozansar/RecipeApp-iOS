//
//  Debouncer.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 19/10/2020.
//

import Foundation

/// Throttles rapid repeated invocations by executing only the most recently scheduled action after a delay.
@MainActor
final class Debouncer {
    private let delay: TimeInterval
    private var workItem: DispatchWorkItem?

    /// Creates a debouncer with the specified quiet period.
    ///
    /// - Parameter delay: The delay in seconds before executing a scheduled action.
    init(delay: TimeInterval) {
        self.delay = delay
    }

    /// Cancels any previously scheduled action and schedules `action` to run on the main queue after `delay`.
    ///
    /// - Parameter action: The closure to execute once the debounce interval elapses.
    func schedule(action: @escaping () -> Void) {
        workItem?.cancel()
        let item = DispatchWorkItem(block: action)
        workItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }

    /// Cancels any pending scheduled action.
    func cancel() {
        workItem?.cancel()
        workItem = nil
    }
}
