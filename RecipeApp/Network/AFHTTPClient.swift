//
//  AFHTTPClient.swift
//  RecipeApp
//
//  Created by Firoz Ansari on 14/10/2020.
//

import Foundation
import Alamofire
import RecipeAPI

/// An `HTTPClient` implementation powered by Alamofire that fetches and decodes a `RecipeList`.
public final class AFHTTPClient: HTTPClient {
    private let session: Session

    /// Creates an Alamofire-backed HTTP client.
    ///
    /// - Parameter session: The Alamofire `Session` used to perform network requests. Defaults to `.default`.
    public init(session: Session = .default) {
        self.session = session
    }

    /// Performs an HTTP GET request and decodes the response body into a `RecipeList`.
    ///
    /// - Parameters:
    ///   - url: The remote URL to fetch.
    ///   - completion: Called with either the decoded `RecipeList` or the underlying networking/decoding error.
    public func get(from url: URL, completion: @escaping (HTTPClient.Result) -> Void) {
        session.request(url)
            .validate()
            .responseDecodable(of: RecipeList.self) { response in
                switch response.result {
                case let .success(value):
                    completion(.success(value))
                case let .failure(error):
                    completion(.failure(error))
                }
            }
    }
}
