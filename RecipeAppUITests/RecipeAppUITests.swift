//
//  RecipeAppUITests.swift
//  RecipeAppUITests
//
//  Created by Firoz Ansari on 13/10/2020.
//

import XCTest

final class RecipeAppUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAppLaunchesWithRecipesTitle() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["Recipes"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testSelectingRecipeOpensDetailView() throws {
        let app = XCUIApplication()
        app.launch()

        let firstCell = app.collectionViews.cells.firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 10))
        firstCell.tap()

        XCTAssertTrue(app.staticTexts["Ingredients"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Instructions"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
