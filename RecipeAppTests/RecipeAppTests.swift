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
        XCTAssertEqual(sut.adapter.cellHeight, 264)
        XCTAssertEqual(sut.collectionView.numberOfItems(inSection: 0), 1)

        let cell = sut.adapter.collectionView(
            sut.collectionView,
            cellForItemAt: IndexPath(item: 0, section: 0)
        ) as? RecipeCell

        XCTAssertEqual(cell?.label.text, "Green Curry")
        XCTAssertEqual(cell?.cuisineBadgeLabel.text, "Liquid")
        XCTAssertEqual(cell?.cuisineBadgeView.isHidden, false)
        XCTAssertEqual(cell?.timeBadgeLabel.text, "10 min")
        XCTAssertEqual(cell?.timeBadgeView.isHidden, false)
        XCTAssertEqual(cell?.subtitleLabel.text, "1 ingredient · 1 step")
        XCTAssertEqual(imageLoader.loadedURLs, [URL(string: imageURL)!])

        cell?.prepareForReuse()
        XCTAssertNil(cell?.label.text)
        XCTAssertNil(cell?.subtitleLabel.text)
        XCTAssertEqual(cell?.cuisineBadgeView.isHidden, true)
        XCTAssertEqual(cell?.timeBadgeView.isHidden, true)
    }

    func test_recipeFlowController_start_setsHomeViewControllerAsRoot() {
        let loader = RecipeLoaderStub(result: .success([]))
        let sut = RecipeFlowController(recipeLoader: loader)

        sut.start()

        XCTAssertEqual(sut.viewControllers.count, 1)
        XCTAssertTrue(sut.viewControllers.first is HomeViewController)
    }

    func test_recipeFlowController_selectingRecipe_pushesRecipeDetailViewController() throws {
        let recipe = makeRecipe(name: "Classic Margherita Pizza")
        let loader = RecipeLoaderStub(result: .success([recipe]))
        let imageLoader = RecipeImageLoaderSpy()
        let sut = RecipeFlowController(recipeLoader: loader, imageLoader: imageLoader)

        sut.start()
        let home = try XCTUnwrap(sut.viewControllers.first as? HomeViewController)
        home.select?(recipe)

        XCTAssertEqual(sut.viewControllers.count, 2)
        let detail = try XCTUnwrap(sut.topViewController as? RecipeDetailViewController)
        XCTAssertEqual(detail.recipe, recipe)
    }

    // MARK: - RecipeDetailViewController Tests

    func test_recipeDetailViewController_viewDidLoad_displaysRecipeContentAndLoadsImage() {
        let imageURL = "https://cdn.dummyjson.com/recipe-images/1.webp"
        let recipe = Recipe(
            name: "Classic Margherita Pizza",
            ingredients: [
                Ingredient(quantity: "", name: "Pizza dough", type: "Italian"),
                Ingredient(quantity: "1 cup", name: "Tomato sauce", type: "Italian")
            ],
            steps: ["Preheat oven.", "Bake for 12 minutes."],
            timers: [20, 15],
            imageURL: imageURL,
            originalURL: "https://dummyjson.com/recipes/1"
        )
        let imageLoader = RecipeImageLoaderSpy()
        let sut = RecipeDetailViewController(recipe: recipe, imageLoader: imageLoader)

        sut.loadViewIfNeeded()

        XCTAssertEqual(sut.title, "Classic Margherita Pizza")
        XCTAssertEqual(sut.titleLabel.text, "Classic Margherita Pizza")
        XCTAssertEqual(imageLoader.loadedURLs, [URL(string: imageURL)!])
        XCTAssertEqual(sut.metadataStackView.arrangedSubviews.count, 4) // Cuisine, Prep, Cook + spacer
        XCTAssertEqual(sut.ingredientsStackView.arrangedSubviews.count, 2)
        XCTAssertEqual(sut.stepsStackView.arrangedSubviews.count, 2)
    }

    func test_recipeDetailViewController_handlesEmptySectionsAndEmptyImageURL() {
        let recipe = Recipe(
            name: "Minimal Dish",
            ingredients: [],
            steps: [],
            timers: [],
            imageURL: "",
            originalURL: ""
        )
        let imageLoader = RecipeImageLoaderSpy()
        let sut = RecipeDetailViewController(recipe: recipe, imageLoader: imageLoader)

        sut.loadViewIfNeeded()

        XCTAssertEqual(sut.titleLabel.text, "Minimal Dish")
        XCTAssertTrue(imageLoader.loadedURLs.isEmpty)
        XCTAssertTrue(sut.metadataStackView.arrangedSubviews.isEmpty)
        XCTAssertTrue(sut.ingredientsStackView.arrangedSubviews.isEmpty)
        XCTAssertTrue(sut.stepsStackView.arrangedSubviews.isEmpty)
        XCTAssertEqual(sut.contentStackView.arrangedSubviews.count, 2) // Hero image + title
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
        XCTAssertEqual(url.scheme, "https")
    }

    // MARK: - DummyJSON Decoding & AFHTTPClient Tests

    func test_dummyJSONRecipeResponse_decodesAndMapsAllFields() throws {
        let json = """
        {
            "recipes": [
                {
                    "id": 1,
                    "name": "Classic Margherita Pizza",
                    "ingredients": ["Pizza dough", "Tomato sauce"],
                    "instructions": ["Preheat the oven.", "Bake for 12 minutes."],
                    "prepTimeMinutes": 20,
                    "cookTimeMinutes": 15,
                    "cuisine": "Italian",
                    "image": "https://cdn.dummyjson.com/recipe-images/1.webp"
                }
            ],
            "total": 50,
            "skip": 0,
            "limit": 1
        }
        """

        let payload = try JSONDecoder().decode(DummyJSONRecipeResponse.self, from: Data(json.utf8))
        let recipes = payload.recipeList

        XCTAssertEqual(recipes.count, 1)
        let recipe = try XCTUnwrap(recipes.first)
        XCTAssertEqual(recipe.name, "Classic Margherita Pizza")
        XCTAssertEqual(
            recipe.ingredients,
            [
                Ingredient(quantity: "", name: "Pizza dough", type: "Italian"),
                Ingredient(quantity: "", name: "Tomato sauce", type: "Italian")
            ]
        )
        XCTAssertEqual(recipe.steps, ["Preheat the oven.", "Bake for 12 minutes."])
        XCTAssertEqual(recipe.timers, [20, 15])
        XCTAssertEqual(recipe.imageURL, "https://cdn.dummyjson.com/recipe-images/1.webp")
        XCTAssertEqual(recipe.originalURL, "https://dummyjson.com/recipes/1")
    }

    func test_dummyJSONRecipeResponse_handlesMissingOptionalFieldsAndEmptyList() throws {
        let json = """
        {
            "recipes": [
                {
                    "id": 42,
                    "name": "Simple Toast",
                    "ingredients": ["Bread"],
                    "instructions": ["Toast bread."],
                    "image": "https://cdn.dummyjson.com/recipe-images/42.webp"
                }
            ]
        }
        """

        let payload = try JSONDecoder().decode(DummyJSONRecipeResponse.self, from: Data(json.utf8))
        let recipe = try XCTUnwrap(payload.recipeList.first)

        XCTAssertEqual(recipe.ingredients, [Ingredient(quantity: "", name: "Bread", type: "")])
        XCTAssertTrue(recipe.timers.isEmpty)
        XCTAssertEqual(recipe.originalURL, "https://dummyjson.com/recipes/42")

        let emptyPayload = try JSONDecoder().decode(DummyJSONRecipeResponse.self, from: Data(#"{"recipes":[]}"#.utf8))
        XCTAssertTrue(emptyPayload.recipeList.isEmpty)
    }

    func test_afHTTPClient_get_deliversMappedRecipesOnValidResponse() {
        let url = URL(string: "https://dummyjson.com/recipes")!
        let json = """
        {
            "recipes": [
                {
                    "id": 7,
                    "name": "Thai Green Curry",
                    "ingredients": ["Green curry paste", "Coconut milk"],
                    "instructions": ["Simmer curry paste with coconut milk."],
                    "prepTimeMinutes": 15,
                    "cookTimeMinutes": 25,
                    "cuisine": "Thai",
                    "image": "https://cdn.dummyjson.com/recipe-images/7.webp"
                }
            ]
        }
        """

        let client = makeHTTPClient { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            return (response, Data(json.utf8))
        }

        let expectation = expectation(description: "AFHTTPClient decodes recipes")
        var capturedResult: HTTPClient.Result?

        client.get(from: url) { result in
            capturedResult = result
            expectation.fulfill()
        }

        waitForExpectations(timeout: 2.0)

        switch capturedResult {
        case let .success(recipes):
            XCTAssertEqual(recipes.count, 1)
            XCTAssertEqual(recipes.first?.name, "Thai Green Curry")
            XCTAssertEqual(recipes.first?.imageURL, "https://cdn.dummyjson.com/recipe-images/7.webp")
        default:
            XCTFail("Expected success with decoded recipes, got \(String(describing: capturedResult))")
        }
    }

    func test_afHTTPClient_get_deliversFailureOnHTTPErrorStatus() {
        let url = URL(string: "https://dummyjson.com/recipes")!
        let client = makeHTTPClient { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 500,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data())
        }

        let expectation = expectation(description: "AFHTTPClient fails on HTTP 500")
        var capturedResult: HTTPClient.Result?

        client.get(from: url) { result in
            capturedResult = result
            expectation.fulfill()
        }

        waitForExpectations(timeout: 2.0)

        if case .failure = capturedResult {
            // Expected failure
        } else {
            XCTFail("Expected failure on HTTP 500, got \(String(describing: capturedResult))")
        }
    }

    func test_afHTTPClient_get_deliversFailureOnMalformedJSON() {
        let url = URL(string: "https://dummyjson.com/recipes")!
        let client = makeHTTPClient { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            return (response, Data("not valid json".utf8))
        }

        let expectation = expectation(description: "AFHTTPClient fails on malformed JSON")
        var capturedResult: HTTPClient.Result?

        client.get(from: url) { result in
            capturedResult = result
            expectation.fulfill()
        }

        waitForExpectations(timeout: 2.0)

        if case .failure = capturedResult {
            // Expected failure
        } else {
            XCTFail("Expected failure on malformed JSON, got \(String(describing: capturedResult))")
        }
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

    private func makeHTTPClient(
        handler: @escaping @Sendable (URLRequest) throws -> (HTTPURLResponse, Data)
    ) -> AFHTTPClient {
        StubURLProtocol.setHandler(handler)
        addTeardownBlock {
            StubURLProtocol.setHandler(nil)
        }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return AFHTTPClient(configuration: configuration)
    }
}

private final class StubURLProtocol: URLProtocol {
    private static let lock = NSLock()
    private nonisolated(unsafe) static var requestHandler: (@Sendable (URLRequest) throws -> (HTTPURLResponse, Data))?

    static func setHandler(_ handler: (@Sendable (URLRequest) throws -> (HTTPURLResponse, Data))?) {
        lock.lock()
        defer { lock.unlock() }
        requestHandler = handler
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        Self.lock.lock()
        let handler = Self.requestHandler
        Self.lock.unlock()

        guard let handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }

        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
