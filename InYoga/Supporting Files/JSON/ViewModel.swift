//
//  ViewModel.swift
//  InYoga
//
//  Created by Iurii Dolotov on 1.08.22.
//

import Foundation

class ViewModel {
    var jsonModels = [JSONModel]()
    
    /// Function that returns the model for the cell at indexPath
    /// - Parameters:
    ///     - indexPath : the index path related to cell
    /// - Returns: JSon model object at index path
    func data(forRowAt indexPath: IndexPath) -> JSONModel {
        return jsonModels[indexPath.row]
    }
    
    /// Function that returns number of rows
    /// - Returns: Total count of json models
    func numberOfRows() -> Int {
        return jsonModels.count
    }
    
    /// Function that requests for the json Feed from url
    /// - Parameters:
    ///     - completion: Completion handler
    /// The last list downloaded, so Home shows the workouts instantly
    /// (and offline) while the new list loads.
    private static var savedFeed: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("yoga.json")
    }

    /// Calls `completion` on the main thread: first with the saved list (if any),
    /// then again when the server's list arrives.
    func requestJsonFeedAPI(completion: @escaping (String?) -> Void) {
        if let saved = try? Data(contentsOf: Self.savedFeed), let feed = Self.parse(saved) {
            jsonModels = feed.models
            completion(feed.title)
        }
        guard let jsonURL = URL(string: Constants.jsonYogaURL) else { return }
        var request = URLRequest(url: jsonURL)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        URLSession.shared.dataTask(with: request) { [weak self] data, _, error in
            if let error { print(error.localizedDescription) }
            guard let data, let feed = Self.parse(data) else { return }
            try? data.write(to: Self.savedFeed, options: .atomic)
            DispatchQueue.main.async {
                self?.jsonModels = feed.models
                completion(feed.title)
                WatchSync.shared.sendProgress()
            }
        }.resume()
    }

    /// The last saved list (for the Apple Watch).
    static func savedModels() -> [JSONModel] {
        guard let data = try? Data(contentsOf: savedFeed), let feed = parse(data) else { return [] }
        return feed.models
    }

    /// Same decoding as 1.0 (the file is read as Windows-1250 text).
    private static func parse(_ data: Data) -> (title: String?, models: [JSONModel])? {
        guard let text = String(data: data, encoding: .windowsCP1250),
              let utf8 = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: utf8, options: .allowFragments) as? [String: Any],
              let rows = json[Constants.jsonKeyRow] as? [[String: Any]],
              var models = JSONModel.parse(json: rows)
        else { return nil }
        // Micah's workout pictures, or the original ones: see AppImages.swift.
        for i in models.indices {
            if let image = models[i].image { models[i].image = AppImages.workout(image) }
        }
        return (json[Constants.jsonKeyTitle] as? String, models)
    }
}
