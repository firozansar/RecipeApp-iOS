//
//  AFHTTPClient.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import Foundation
import Alamofire
import RecipeAPI

/// Response envelope returned by the DummyJSON Recipes API (`https://dummyjson.com/recipes`).
struct DummyJSONRecipeResponse: Decodable, Sendable {
    /// A single recipe entry in the DummyJSON response payload.
    struct Item: Decodable, Sendable {
        let id: Int
        let name: String
        let ingredients: [String]
        let instructions: [String]
        let prepTimeMinutes: Int?
        let cookTimeMinutes: Int?
        let cuisine: String?
        let image: String

        /// Converts this API item into the domain `RecipeAPI.Recipe` model.
        func toRecipe() -> Recipe {
            let ingredientType = cuisine ?? ""
            let mappedIngredients = ingredients.map {
                Ingredient(quantity: "", name: $0, type: ingredientType)
            }
            let timers = [prepTimeMinutes, cookTimeMinutes].compactMap { $0 }

            return Recipe(
                name: name,
                ingredients: mappedIngredients,
                steps: instructions,
                timers: timers,
                imageURL: image,
                originalURL: "https://dummyjson.com/recipes/\(id)"
            )
        }
    }

    let recipes: [Item]

    /// Maps the decoded API items into a `RecipeList`.
    var recipeList: RecipeList {
        recipes.map { $0.toRecipe() }
    }
}

/// An `HTTPClient` implementation powered by Alamofire that fetches and decodes recipes into a `RecipeList`.
public final class AFHTTPClient: HTTPClient {
    private let session: Session

    /// Creates an Alamofire-backed HTTP client.
    ///
    /// - Parameter session: The Alamofire `Session` used to perform network requests. Defaults to `.default`.
    public init(session: Session = .default) {
        self.session = session
    }

    /// Creates an Alamofire-backed HTTP client using a custom `URLSessionConfiguration`.
    ///
    /// - Parameter configuration: The session configuration used to build the underlying Alamofire `Session`.
    public convenience init(configuration: URLSessionConfiguration) {
        self.init(session: Session(configuration: configuration))
    }

    /// Performs an HTTP GET request and decodes the DummyJSON response body into a `RecipeList`.
    ///
    /// - Parameters:
    ///   - url: The remote URL to fetch.
    ///   - completion: Called with either the decoded `RecipeList` or the underlying networking/decoding error.
    public func get(from url: URL, completion: @escaping (HTTPClient.Result) -> Void) {
        session.request(url)
            .validate()
            .responseDecodable(of: DummyJSONRecipeResponse.self) { response in
                switch response.result {
                case let .success(payload):
                    completion(.success(payload.recipeList))
                case let .failure(error):
                    completion(.failure(error))
                }
            }
    }
}
