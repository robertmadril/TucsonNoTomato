import Foundation

struct User: Codable, Identifiable {
    let id: Int
    let username: String
    let email: String
    let displayName: String?
    let avatarUrl: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, username, email
        case displayName = "display_name"
        case avatarUrl = "avatar_url"
        case createdAt = "created_at"
    }
}
