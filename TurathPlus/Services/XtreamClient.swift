import Foundation

enum XtreamClientError: LocalizedError {
    case invalidConfiguration
    case invalidURL
    case badResponse(Int)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidConfiguration:
            return "تحقق من رابط الخادم واسم المستخدم وكلمة المرور."
        case .invalidURL:
            return "رابط الخادم غير صالح."
        case .badResponse(let code):
            return "تعذّر الوصول للخادم (رمز \(code))."
        case .decodingFailed:
            return "وصل رد غير مفهوم من الخادم."
        }
    }
}

/// Generic client for user-owned / authorized Xtream-compatible media servers.
struct XtreamClient {
    let baseURL: URL
    let username: String
    let password: String

    private struct RawCategory: Decodable {
        let category_id: String?
        let category_name: String?
    }

    private struct RawLiveStream: Decodable {
        let stream_id: Int?
        let name: String?
        let stream_icon: String?
        let category_id: String?
    }

    private struct RawVODStream: Decodable {
        let stream_id: Int?
        let name: String?
        let stream_icon: String?
        let rating: String?
        let category_id: String?
        let container_extension: String?
        let added: String?
    }

    init(config: SourceConfig) throws {
        let trimmed = config.serverURLString.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http",
              !config.username.isEmpty,
              !config.password.isEmpty else {
            throw XtreamClientError.invalidConfiguration
        }
        self.baseURL = url
        self.username = config.username
        self.password = config.password
    }

    func fetchCatalog() async throws -> (items: [MediaItem], categories: [MediaCategory]) {
        async let liveCatsTask: [RawCategory] = fetch(action: "get_live_categories")
        async let vodCatsTask: [RawCategory] = fetch(action: "get_vod_categories")
        async let liveTask: [RawLiveStream] = fetch(action: "get_live_streams")
        async let vodTask: [RawVODStream] = fetch(action: "get_vod_streams")

        let (liveCats, vodCats, liveStreams, vodStreams) = try await (liveCatsTask, vodCatsTask, liveTask, vodTask)

        var categories: [MediaCategory] = []
        for (idx, c) in liveCats.enumerated() {
            guard let id = c.category_id, let name = c.category_name else { continue }
            categories.append(MediaCategory(id: "live-\(id)", name: name, kind: .live, sortOrder: idx))
        }
        for (idx, c) in vodCats.enumerated() {
            guard let id = c.category_id, let name = c.category_name else { continue }
            categories.append(MediaCategory(id: "movie-\(id)", name: name, kind: .movie, sortOrder: idx))
        }

        var items: [MediaItem] = []
        for s in liveStreams {
            guard let sid = s.stream_id, let name = s.name else { continue }
            let url = baseURL.appendingPathComponent("live/\(username)/\(password)/\(sid).m3u8")
            items.append(MediaItem(
                id: "live-\(sid)",
                kind: .live,
                title: name,
                year: nil,
                rating: nil,
                genre: nil,
                categoryIDs: s.category_id.map { ["live-\($0)"] } ?? [],
                posterURL: s.stream_icon.flatMap(URL.init(string:)),
                streamURL: url,
                trailerURL: nil,
                plot: nil,
                cast: nil,
                director: nil,
                addedAt: Date(),
                seasons: []
            ))
        }

        for m in vodStreams {
            guard let sid = m.stream_id, let name = m.name else { continue }
            let ext = m.container_extension ?? "mp4"
            let url = baseURL.appendingPathComponent("movie/\(username)/\(password)/\(sid).\(ext)")
            let addedDate = m.added.flatMap(Double.init).map(Date.init(timeIntervalSince1970:)) ?? Date()
            items.append(MediaItem(
                id: "movie-\(sid)",
                kind: .movie,
                title: name,
                year: nil,
                rating: m.rating.flatMap(Double.init),
                genre: nil,
                categoryIDs: m.category_id.map { ["movie-\($0)"] } ?? [],
                posterURL: m.stream_icon.flatMap(URL.init(string:)),
                streamURL: url,
                trailerURL: nil,
                plot: nil,
                cast: nil,
                director: nil,
                addedAt: addedDate,
                seasons: []
            ))
        }

        return (items, categories)
    }

    private func fetch<T: Decodable>(action: String) async throws -> T {
        var components = URLComponents(url: baseURL.appendingPathComponent("player_api.php"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "username", value: username),
            URLQueryItem(name: "password", value: password),
            URLQueryItem(name: "action", value: action)
        ]
        guard let url = components?.url else {
            throw XtreamClientError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw XtreamClientError.badResponse(http.statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw XtreamClientError.decodingFailed
        }
    }
}
