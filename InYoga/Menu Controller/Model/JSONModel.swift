

import Foundation

struct JSONModel: Codable {
    
    var id: Int?
    var title: String?
    var description: String?
    var shortDescription: String?
    var image: String?
    var backgroundImage: String?
    var videoUrl: String?
    var duration: String?
    var streamID: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title = "title"
        case description = "description"
        case shortDescription = "shortDescription"
        case image = "imageUrl"
        case backgroundImage = "backgroundImageUrl"
        case videoUrl = "videoUrl"
        case duration = "duration"
        case streamID = "streamID"
    }
}

extension JSONModel {
    static func parse(json: [Dictionary<String,Any>]) -> [JSONModel]? {
        if let jsonData = try? JSONSerialization.data(withJSONObject: json, options: []) {
            do {
                let decoder = JSONDecoder()
                let response = try decoder.decode([JSONModel].self, from: jsonData)
                return response
            }
            catch {
                debugPrint(error)
            }
        }
        return nil
    }
}

