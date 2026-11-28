//
//  RecipeAppTests.swift
//  RecipeAppTests
//
//  Created by Firoz Ansari on 13/10/2020.
//

import UIKit
import XCTest
import RecipeAPI
@testable import RecipeApp

@MainActor
final class RecipeAppTests: XCTestCase {

    // MARK: - RecipeViewModel Tests

    func test_recipeViewModel_loadRecipes_deliversRecipesOnSuccess() {
        let expected = [makeRecipe(name: "Roast Chicken"), makeRecipe(name: "Tomato Soup")]
        let loader = RecipeLoaderStub(result: .success(expected))
        let sut = RecipeViewModel(recipeLoader: loader)

        var successCount = 0
        var failureCount = 0
        sut.onLoadSuccess = { successCount += 1 }
        sut.onLoadFailure = { failureCount += 1 }

        sut.loadRecipes()

        XCTAssertEqual(loader.loadCallCount, 1)
        XCTAssertEqual(sut.recipeList, expected)
        XCTAssertEqual(successCount, 1)
        XCTAssertEqual(failureCount, 0)
    }

    func test_recipeViewModel_loadRecipes_notifiesFailureOnError() {
        let loader = RecipeLoaderStub(result: .failure(.HTTPClientError))
        let sut = RecipeViewModel(recipeLoader: loader)

        var successCount = 0
        var failureCount = 0
        sut.onLoadSuccess = { successCount += 1 }
        sut.onLoadFailure = { failureCount += 1 }

        sut.loadRecipes()

        XCTAssertEqual(loader.loadCallCount, 1)
        XCTAssertTrue(sut.recipeList.isEmpty)
        XCTAssertEqual(successCount, 0)
        XCTAssertEqual(failureCount, 1)
    }

    // MARK: - HomeViewController & RecipeListViewController Tests

    func test_homeViewController_viewDidLoad_setsTitleAndLoadsRecipes() {
        let expected = [makeRecipe(name: "Pasta Carbonara")]
        let loader = RecipeLoaderStub(result: .success(expected))
        let imageLoader = RecipeImageLoaderSpy()
        let sut = HomeViewController(recipeLoader: loader, imageLoader: imageLoader)

        var loadSuccessCalled = false
        sut.onLoadSuccess = { loadSuccessCalled = true }

        sut.loadViewIfNeeded()

        XCTAssertEqual(sut.title, "Recipes")
        XCTAssertEqual(loader.loadCallCount, 1)
        XCTAssertTrue(loadSuccessCalled)
        XCTAssertNotNil(sut.navigationItem.searchController)
    }

    func test_homeViewController_viewDidLoad_notifiesOnFailure() {
        let loader = RecipeLoaderStub(result: .failure(.HTTPClientError))
        let sut = HomeViewController(recipeLoader: loader, imageLoader: RecipeImageLoaderSpy())

        var loadFailureCalled = false
        sut.onLoadFailure = { loadFailureCalled = true }

        sut.loadViewIfNeeded()

        XCTAssertEqual(loader.loadCallCount, 1)
        XCTAssertTrue(loadFailureCalled)
    }

    func test_recipeListViewController_handleRecipes_configuresCellsAndTriggersImageLoader() {
        let imageURL = "https://example.com/curry.jpg"
        let recipe = makeRecipe(name: "Green Curry", imageURL: imageURL)
        let imageLoader = RecipeImageLoaderSpy()
        let sut = RecipeListViewController(imageLoader: imageLoader)

        sut.loadViewIfNeeded()
        sut.handle(recipes: [recipe])

        XCTAssertEqual(sut.adapter.items, [recipe])
        XCTAssertEqual(sut.collectionView.numberOfItems(inSection: 0), 1)

        let cell = sut.adapter.collectionView(
            sut.collectionView,
            cellForItemAt: IndexPath(item: 0, section: 0)
        ) as? RecipeCell

        XCTAssertEqual(cell?.label.text, "Green Curry")
        XCTAssertEqual(imageLoader.loadedURLs, [URL(string: imageURL)!])
    }

    func test_recipeFlowController_start_setsHomeViewControllerAsRoot() {
        let loader = RecipeLoaderStub(result: .success([]))
        let sut = RecipeFlowController(recipeLoader: loader)

        sut.start()

        XCTAssertEqual(sut.viewControllers.count, 1)
        XCTAssertTrue(sut.viewControllers.first is HomeViewController)
    }

    // MARK: - RecipeUIComposer Tests

    func test_recipeUIComposer_collectionComposedWith_loadsRecipesIntoCollectionView() {
        let expected = [makeRecipe(name: "Ramen"), makeRecipe(name: "Gyoza")]
        let loader = RecipeLoaderStub(result: .success(expected))
        let imageLoader = RecipeImageLoaderSpy()
        let sut = RecipeUIComposer.collectionComposedWith(recipeLoader: loader, imageLoader: imageLoader)

        sut.loadViewIfNeeded()

        XCTAssertEqual(sut.collectionView.numberOfItems(inSection: 0), 2)
    }

    // MARK: - Adapter Tests

    func test_adapter_reportsItemCountAndForwardsSelection() {
        let adapter = Adapter<String, RecipeCell>()
        adapter.items = ["First", "Second"]

        var selectedItem: String?
        adapter.select = { selectedItem = $0 }

        let collectionView = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 480), collectionViewLayout: UICollectionViewFlowLayout())
        collectionView.register(cellType: RecipeCell.self)

        XCTAssertEqual(adapter.numberOfSections(in: collectionView), 1)
        XCTAssertEqual(adapter.collectionView(collectionView, numberOfItemsInSection: 0), 2)

        adapter.collectionView(collectionView, didSelectItemAt: IndexPath(item: 1, section: 0))
        XCTAssertEqual(selectedItem, "Second")

        let size = adapter.collectionView(
            collectionView,
            layout: collectionView.collectionViewLayout,
            sizeForItemAt: IndexPath(item: 0, section: 0)
        )
        XCTAssertEqual(size, CGSize(width: 320, height: 60))
    }

    // MARK: - Utility & Extension Tests

    func test_uiColorHex_parsesValidHexWithAndWithoutHash() {
        let withHash = UIColor(hex: "#9E6BE0")
        let withoutHash = UIColor(hex: "9E6BE0")

        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        withHash.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        withoutHash.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)

        XCTAssertEqual(r1, 0x9E / 255.0, accuracy: 0.001)
        XCTAssertEqual(g1, 0x6B / 255.0, accuracy: 0.001)
        XCTAssertEqual(b1, 0xE0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(a1, 1.0, accuracy: 0.001)
        XCTAssertEqual(r1, r2, accuracy: 0.001)
        XCTAssertEqual(g1, g2, accuracy: 0.001)
        XCTAssertEqual(b1, b2, accuracy: 0.001)
    }

    func test_uiColorHex_fallsBackToWhiteOnInvalidHex() {
        let invalidLength = UIColor(hex: "#FFF")
        let invalidChars = UIColor(hex: "#ZZZZZZ")

        var white1: CGFloat = 0, alpha1: CGFloat = 0
        var white2: CGFloat = 0, alpha2: CGFloat = 0
        XCTAssertTrue(invalidLength.getWhite(&white1, alpha: &alpha1))
        XCTAssertTrue(invalidChars.getWhite(&white2, alpha: &alpha2))
        XCTAssertEqual(white1, 1.0, accuracy: 0.001)
        XCTAssertEqual(white2, 1.0, accuracy: 0.001)
    }

    func test_urlSafeString_constructsValidURL() {
        let url = URL(safeString: Constant.endpoint)
        XCTAssertEqual(url.absoluteString, Constant.endpoint)
    }

    func test_debouncer_executesOnlyLastScheduledAction() {
        let debouncer = Debouncer(delay: 0.05)
        let expectation = expectation(description: "Debounced action runs once")
        var executedValues = [Int]()

        debouncer.schedule { executedValues.append(1) }
        debouncer.schedule { executedValues.append(2) }
        debouncer.schedule {
            executedValues.append(3)
            expectation.fulfill()
        }

        waitForExpectations(timeout: 1.0)
        XCTAssertEqual(executedValues, [3])
    }

    func test_debouncer_cancel_preventsScheduledActionFromRunning() {
        let debouncer = Debouncer(delay: 0.05)
        var didRun = false

        debouncer.schedule { didRun = true }
        debouncer.cancel()

        let expectation = expectation(description: "Wait past debounce window")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }

        waitForExpectations(timeout: 1.0)
        XCTAssertFalse(didRun)
    }

    // MARK: - Helpers

    private func makeRecipe(
        name: String,
        imageURL: String = "https://example.com/recipe.jpg",
        originalURL: String = "https://example.com/recipe"
    ) -> Recipe {
        Recipe(
            name: name,
            ingredients: [Ingredient(quantity: "1 cup", name: "Water", type: "Liquid")],
            steps: ["Combine and cook"],
            timers: [10],
            imageURL: imageURL,
            originalURL: originalURL
        )
    }

    private final class RecipeLoaderStub: RecipeLoader {
        private let result: RecipeLoader.Result
        private(set) var loadCallCount = 0

        init(result: RecipeLoader.Result) {
            self.result = result
        }

        func load(completion: @escaping (RecipeLoader.Result) -> Void) {
            loadCallCount += 1
            completion(result)
        }
    }

    private final class RecipeImageLoaderSpy: RecipeImageLoader {
        private(set) var loadedURLs = [URL]()

        func loadImage(from url: URL, into view: UIImageView) {
            loadedURLs.append(url)
        }
    }
}
