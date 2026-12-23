import Foundation

enum MediaKind: String, Codable, CaseIterable, Identifiable {
    case movie = "movie"
    case series = "series"
    case live = "live"

    var id: String { rawValue }

    var titleAR: String {
        switch self {
        case .movie: return "الأفلام"
        case .series: return "المسلسلات"
        case .live: return "البث المباشر"
        }
    }

    var singularAR: String {
        switch self {
        case .movie: return "فيلم"
        case .series: return "مسلسل"
        case .live: return "قناة"
        }
    }
}

struct MediaCategory: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let kind: MediaKind
    let sortOrder: Int
}

struct Episode: Identifiable, Codable, Hashable {
    let id: String
    let seasonNumber: Int
    let episodeNumber: Int
    let title: String
    let durationMinutes: Int
    let summary: String
    let streamURL: URL?
}

struct Season: Identifiable, Codable, Hashable {
    var id: Int { number }
    let number: Int
    let title: String
    let episodes: [Episode]
}

struct MediaItem: Identifiable, Codable, Hashable {
    let id: String
    let kind: MediaKind
    let title: String
    let year: String?
    let rating: Double?
    let genre: String?
    let categoryIDs: [String]
    let posterURL: URL?
    let streamURL: URL?
    let trailerURL: URL?
    let plot: String?
    let cast: String?
    let director: String?
    let addedAt: Date
    let seasons: [Season]

    var isLive: Bool { kind == .live }
    var firstPlayableURL: URL? {
        if let streamURL { return streamURL }
        return seasons.first?.episodes.first?.streamURL
    }
}

struct WatchProgress: Codable, Hashable {
    let itemID: String
    let episodeID: String?
    var positionSeconds: Double
    var durationSeconds: Double
    var updatedAt: Date

    var fraction: Double {
        guard durationSeconds > 0 else { return 0 }
        return min(max(positionSeconds / durationSeconds, 0), 1)
    }

    var isCompleted: Bool {
        fraction >= 0.92
    }
}

enum DownloadStatus: String, Codable {
    case queued
    case downloading
    case paused
    case completed
    case failed

    var labelAR: String {
        switch self {
        case .queued: return "بالانتظار"
        case .downloading: return "جارٍ التحميل"
        case .paused: return "متوقف مؤقتاً"
        case .completed: return "تم التحميل"
        case .failed: return "تعذّر التحميل"
        }
    }
}

struct DownloadRecord: Identifiable, Codable, Hashable {
    let id: String
    let itemID: String
    let episodeID: String?
    let title: String
    let posterURL: URL?
    let sourceURL: URL
    var localFileName: String?
    var progress: Double
    var bytesWritten: Int64
    var status: DownloadStatus
    var createdAt: Date
}

enum SourceType: String, Codable, CaseIterable, Identifiable {
    case demo = "demo"
    case m3u = "m3u"
    case xtream = "xtream"

    var id: String { rawValue }

    var labelAR: String {
        switch self {
        case .demo: return "المكتبة المفتوحة المدمجة"
        case .m3u: return "قائمة M3U / M3U8"
        case .xtream: return "خادم متوافق مع Xtream"
        }
    }
}

struct SourceConfig: Codable, Equatable {
    var type: SourceType = .demo
    var displayName: String = "تراث بلس (المكتبة المفتوحة)"
    var m3uURLString: String = ""
    var serverURLString: String = ""
    var username: String = ""
    var password: String = ""
}

enum SortField: String, CaseIterable, Identifiable {
    case added = "added"
    case title = "title"
    case year = "year"
    case rating = "rating"

    var id: String { rawValue }

    var labelAR: String {
        switch self {
        case .added: return "تاريخ الإضافة"
        case .title: return "الاسم"
        case .year: return "السنة"
        case .rating: return "التقييم"
        }
    }
}

enum WatchFilter: String, CaseIterable, Identifiable {
    case all = "all"
    case unwatched = "unwatched"
    case watched = "watched"
    case favorites = "favorites"

    var id: String { rawValue }

    var labelAR: String {
        switch self {
        case .all: return "الكل"
        case .unwatched: return "لم أشاهده"
        case .watched: return "شاهدته"
        case .favorites: return "المفضلة"
        }
    }
}

struct PlayableRequest: Identifiable, Hashable {
    let id = UUID()
    let item: MediaItem
    let episode: Episode?
    let url: URL
    let title: String
    let startSeconds: Double
}
