import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case unauthorized
    case serverError(Int, String)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .unauthorized: return "Please log in again"
        case .serverError(let code, let msg): return "Server error \(code): \(msg)"
        case .decodingError(let err): return "Decoding error: \(err.localizedDescription)"
        case .networkError(let err): return err.localizedDescription
        }
    }
}

@MainActor
class APIClient: ObservableObject {
    static let shared = APIClient()

    #if DEBUG
    private let baseURL = "http://localhost:8000/api"
    #else
    private let baseURL = "https://api.tucsonnotomato.com/api"
    #endif

    @Published var token: String? {
        didSet {
            if let token {
                KeychainHelper.save(token, for: "auth_token")
            } else {
                KeychainHelper.delete("auth_token")
            }
        }
    }

    var isAuthenticated: Bool { token != nil }

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    init() {
        self.token = KeychainHelper.load("auth_token")
    }

    private func request<T: Decodable>(
        method: String,
        path: String,
        body: (any Encodable)? = nil,
        authenticated: Bool = true
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw APIError.invalidURL
        }

        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if authenticated, let token {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            req.httpBody = try JSONEncoder().encode(body)
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: req)
        } catch {
            throw APIError.networkError(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.networkError(URLError(.badServerResponse))
        }

        if http.statusCode == 401 {
            throw APIError.unauthorized
        }

        guard (200...299).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw APIError.serverError(http.statusCode, body)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Auth

    func login(username: String, password: String) async throws {
        // OAuth2 form-encoded login
        guard let url = URL(string: "\(baseURL)/auth/login") else {
            throw APIError.invalidURL
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let body = "username=\(username)&password=\(password)"
        req.httpBody = body.data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw APIError.unauthorized
        }
        let tokenResponse = try decoder.decode(TokenResponse.self, from: data)
        self.token = tokenResponse.accessToken
    }

    func register(request: RegisterRequest) async throws -> User {
        let user: User = try await self.request(
            method: "POST", path: "/auth/register", body: request, authenticated: false
        )
        return user
    }

    func logout() {
        token = nil
    }

    // MARK: - Feed

    func getFeed(beforeId: Int? = nil) async throws -> FeedResponse {
        var path = "/feed"
        if let beforeId { path += "?before_id=\(beforeId)" }
        return try await request(method: "GET", path: path)
    }

    // MARK: - Sandwiches

    func createSandwich(
        title: String,
        description: String?,
        ingredients: [String],
        locationName: String?,
        latitude: Double?,
        longitude: Double?
    ) async throws -> Sandwich {
        struct Body: Encodable {
            let title: String
            let description: String?
            let ingredients: [String]
            let locationName: String?
            let latitude: Double?
            let longitude: Double?

            enum CodingKeys: String, CodingKey {
                case title, description, ingredients, latitude, longitude
                case locationName = "location_name"
            }
        }
        return try await request(
            method: "POST",
            path: "/sandwiches",
            body: Body(
                title: title,
                description: description,
                ingredients: ingredients,
                locationName: locationName,
                latitude: latitude,
                longitude: longitude
            )
        )
    }

    func likeSandwich(id: Int) async throws {
        let _: EmptyResponse = try await request(method: "POST", path: "/sandwiches/\(id)/like")
    }

    func unlikeSandwich(id: Int) async throws {
        let _: EmptyResponse = try await request(method: "DELETE", path: "/sandwiches/\(id)/like")
    }

    // MARK: - Friends

    func getFriends() async throws -> [User] {
        return try await request(method: "GET", path: "/friends")
    }

    func addFriend(userId: Int) async throws {
        let _: EmptyResponse = try await request(method: "POST", path: "/friends/\(userId)")
    }
}

private struct EmptyResponse: Decodable {}
