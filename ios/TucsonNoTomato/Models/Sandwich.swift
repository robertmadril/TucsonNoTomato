import Foundation

struct SandwichPhoto: Codable, Identifiable {
    let id: Int
    let url: String
    let sortOrder: Int

    enum CodingKeys: String, CodingKey {
        case id, url
        case sortOrder = "sort_order"
    }
}

struct Sandwich: Codable, Identifiable {
    let id: Int
    let title: String
    let description: String?
    let ingredients: [String]
    let locationName: String?
    let latitude: Double?
    let longitude: Double?
    let createdAt: Date
    let userId: Int
    let username: String
    let photos: [SandwichPhoto]
    let likeCount: Int
    let likedByMe: Bool

    enum CodingKeys: String, CodingKey {
        case id, title, description, ingredients, latitude, longitude, photos, username
        case locationName = "location_name"
        case createdAt = "created_at"
        case userId = "user_id"
        case likeCount = "like_count"
        case likedByMe = "liked_by_me"
    }
}

struct FeedResponse: Codable {
    let items: [Sandwich]
    let nextCursor: String?

    enum CodingKeys: String, CodingKey {
        case items
        case nextCursor = "next_cursor"
    }
}
