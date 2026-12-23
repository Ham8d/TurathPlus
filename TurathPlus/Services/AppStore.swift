import Foundation
import Combine

@MainActor
final class AppStore: ObservableObject {
    @Published var items: [MediaItem] = SampleData.items
    @Published var categories: [MediaCategory] = SampleData.categories
    @Published var favorites: Set<String> = []
    @Published var watchLater: Set<String> = []
    @Published var progressMap: [String: WatchProgress] = [:]
    @Published var downloads: [DownloadRecord] = []
    @Published var sourceConfig: SourceConfig = SourceConfig()

    @Published var seekSeconds: Double = 10
    @Published var autoPlayNext: Bool = true
    @Published var isRefreshing: Bool = false
    @Published var statusMessage: String?

    @Published var activePlayRequest: PlayableRequest?

    private struct PersistedState: Codable {
        var favorites: Set<String>
        var watchLater: Set<String>
        var progressMap: [String: WatchProgress]
        var downloads: [DownloadRecord]
        var sourceConfig: SourceConfig
        var seekSeconds: Double
        var autoPlayNext: Bool
    }

    private let stateURL: URL
    private let downloadsDir: URL

    init() {
        let fm = FileManager.default
        let appSupport = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fm.temporaryDirectory
        let folder = appSupport.appendingPathComponent("TurathPlus", isDirectory: true)
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)

        self.stateURL = folder.appendingPathComponent("state.json")
        self.downloadsDir = folder.appendingPathComponent("Downloads", isDirectory: true)
        try? fm.createDirectory(at: downloadsDir, withIntermediateDirectories: true)

        loadState()
    }

    // MARK: - Computed Lists

    var movies: [MediaItem] { items.filter { $0.kind == .movie } }
    var series: [MediaItem] { items.filter { $0.kind == .series } }
    var liveChannels: [MediaItem] { items.filter { $0.kind == .live } }

    var heroItems: [MediaItem] {
        let featured = items.filter { $0.kind != .live }
        return Array(featured.prefix(5))
    }

    var continueWatching: [MediaItem] {
        let sorted = progressMap.values
            .filter { !$0.isCompleted && $0.positionSeconds > 5 }
            .sorted { $0.updatedAt > $1.updatedAt }
        return sorted.compactMap { entry in
            items.first { $0.id == entry.itemID }
        }
    }

    var favoriteItems: [MediaItem] {
        items.filter { favorites.contains($0.id) && $0.kind != .live }
    }

    var favoriteChannels: [MediaItem] {
        items.filter { favorites.contains($0.id) && $0.kind == .live }
    }

    var watchLaterItems: [MediaItem] {
        items.filter { watchLater.contains($0.id) }
    }

    var historyItems: [MediaItem] {
        progressMap.values
            .sorted { $0.updatedAt > $1.updatedAt }
            .compactMap { entry in items.first { $0.id == entry.itemID } }
    }

    func categories(for kind: MediaKind) -> [MediaCategory] {
        categories.filter { $0.kind == kind }.sorted { $0.sortOrder < $1.sortOrder }
    }

    func items(in category: MediaCategory) -> [MediaItem] {
        items.filter { $0.kind == category.kind && $0.categoryIDs.contains(category.id) }
    }

    func similar(to item: MediaItem) -> [MediaItem] {
        items.filter {
            $0.id != item.id &&
            $0.kind == item.kind &&
            !Set($0.categoryIDs).isDisjoint(with: item.categoryIDs)
        }.prefix(8).map { $0 }
    }

    // MARK: - User Actions

    func toggleFavorite(_ itemID: String) {
        if favorites.contains(itemID) {
            favorites.remove(itemID)
        } else {
            favorites.insert(itemID)
        }
        saveState()
    }

    func toggleWatchLater(_ itemID: String) {
        if watchLater.contains(itemID) {
            watchLater.remove(itemID)
        } else {
            watchLater.insert(itemID)
        }
        saveState()
    }

    func isWatched(_ itemID: String) -> Bool {
        progressMap[itemID]?.isCompleted ?? false
    }

    func markWatched(_ item: MediaItem, watched: Bool) {
        if watched {
            progressMap[item.id] = WatchProgress(
                itemID: item.id,
                episodeID: nil,
                positionSeconds: 100,
                durationSeconds: 100,
                updatedAt: Date()
            )
        } else {
            progressMap.removeValue(forKey: item.id)
        }
        saveState()
    }

    func saveProgress(itemID: String, episodeID: String?, position: Double, duration: Double) {
        guard duration > 0 else { return }
        progressMap[itemID] = WatchProgress(
            itemID: itemID,
            episodeID: episodeID,
            positionSeconds: position,
            durationSeconds: duration,
            updatedAt: Date()
        )
        saveState()
    }

    func play(item: MediaItem, episode: Episode? = nil, fromStart: Bool = false) {
        guard let url = episode?.streamURL ?? item.firstPlayableURL else {
            statusMessage = "الرابط غير صالح أو غير متاح."
            return
        }
        let start = fromStart ? 0 : (progressMap[item.id]?.positionSeconds ?? 0)
        let title = episode.map { "\(item.title) · ح \($0.episodeNumber)" } ?? item.title
        activePlayRequest = PlayableRequest(
            item: item,
            episode: episode,
            url: url,
            title: title,
            startSeconds: item.isLive ? 0 : start
        )
    }

    func nextEpisode(after current: Episode, in item: MediaItem) -> Episode? {
        let all = item.seasons.flatMap(\.episodes)
        guard let idx = all.firstIndex(where: { $0.id == current.id }), idx + 1 < all.count else {
            return nil
        }
        return all[idx + 1]
    }

    // MARK: - Downloads (direct MP4/file downloads only)

    func queueDownload(for item: MediaItem, episode: Episode? = nil) {
        guard !item.isLive, let url = episode?.streamURL ?? item.streamURL else {
            statusMessage = "هذا المحتوى بث مستمر ولا يمكن تحميله."
            return
        }
        if url.pathExtension.lowercased() == "m3u8" {
            statusMessage = "هذا المحتوى بث مستمر (HLS) ولا يمكن تحميله مباشرة."
            return
        }
        let recordID = episode?.id ?? item.id
        if downloads.contains(where: { $0.id == recordID }) {
            return
        }
        let record = DownloadRecord(
            id: recordID,
            itemID: item.id,
            episodeID: episode?.id,
            title: episode.map { "\(item.title) — \($0.title)" } ?? item.title,
            posterURL: item.posterURL,
            sourceURL: url,
            localFileName: nil,
            progress: 0,
            bytesWritten: 0,
            status: .downloading,
            createdAt: Date()
        )
        downloads.insert(record, at: 0)
        saveState()

        Task {
            await performFileDownload(recordID: recordID, url: url)
        }
    }

    func removeDownload(_ record: DownloadRecord) {
        if let name = record.localFileName {
            try? FileManager.default.removeItem(at: downloadsDir.appendingPathComponent(name))
        }
        downloads.removeAll { $0.id == record.id }
        saveState()
    }

    var totalDownloadBytes: Int64 {
        downloads.reduce(0) { $0 + $1.bytesWritten }
    }

    private func performFileDownload(recordID: String, url: URL) async {
        do {
            let (tempURL, _) = try await URLSession.shared.download(from: url)
            let ext = url.pathExtension.isEmpty ? "mp4" : url.pathExtension
            let filename = "\(recordID).\(ext)"
            let destination = downloadsDir.appendingPathComponent(filename)
            try? FileManager.default.removeItem(at: destination)
            try FileManager.default.moveItem(at: tempURL, to: destination)

            let size = (try? FileManager.default.attributesOfItem(atPath: destination.path)[.size] as? Int64) ?? 0
            if let idx = downloads.firstIndex(where: { $0.id == recordID }) {
                downloads[idx].localFileName = filename
                downloads[idx].progress = 1.0
                downloads[idx].bytesWritten = size
                downloads[idx].status = .completed
                saveState()
            }
        } catch {
            if let idx = downloads.firstIndex(where: { $0.id == recordID }) {
                downloads[idx].status = .failed
                saveState()
            }
        }
    }

    // MARK: - Source Loading

    func refreshCatalog() async {
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            switch sourceConfig.type {
            case .demo:
                items = SampleData.items
                categories = SampleData.categories
                statusMessage = "تم تحديث المحتوى التجريبي."
            case .m3u:
                guard let url = URL(string: sourceConfig.m3uURLString.trimmingCharacters(in: .whitespacesAndNewlines)) else {
                    statusMessage = "رابط قائمة M3U غير صالح."
                    return
                }
                let (data, _) = try await URLSession.shared.data(from: url)
                let text = String(decoding: data, as: UTF8.self)
                let parsed = M3UParser.parse(text)
                if parsed.items.isEmpty {
                    statusMessage = "لم يُعثر على قنوات أو عناصر صالحة في القائمة."
                    return
                }
                items = parsed.items
                categories = parsed.categories
                statusMessage = "تم تحميل \(parsed.items.count) عنصر بنجاح."
            case .xtream:
                let client = try XtreamClient(config: sourceConfig)
                let result = try await client.fetchCatalog()
                items = result.items
                categories = result.categories
                statusMessage = "تم تحديث المحتوى (\(result.items.count) عنصر)."
            }
            saveState()
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    func applySource(_ config: SourceConfig) async {
        sourceConfig = config
        saveState()
        await refreshCatalog()
    }

    // MARK: - Maintenance

    func clearHistory() {
        progressMap.removeAll()
        saveState()
        statusMessage = "تم مسح سجل المشاهدة."
    }

    func clearCache() {
        URLCache.shared.removeAllCachedResponses()
        statusMessage = "تم مسح البيانات المؤقتة."
    }

    // MARK: - Persistence

    private func loadState() {
        guard let data = try? Data(contentsOf: stateURL),
              let state = try? JSONDecoder().decode(PersistedState.self, from: data) else {
            return
        }
        favorites = state.favorites
        watchLater = state.watchLater
        progressMap = state.progressMap
        downloads = state.downloads
        sourceConfig = state.sourceConfig
        seekSeconds = state.seekSeconds
        autoPlayNext = state.autoPlayNext
    }

    private func saveState() {
        let state = PersistedState(
            favorites: favorites,
            watchLater: watchLater,
            progressMap: progressMap,
            downloads: downloads,
            sourceConfig: sourceConfig,
            seekSeconds: seekSeconds,
            autoPlayNext: autoPlayNext
        )
        if let data = try? JSONEncoder().encode(state) {
            try? data.write(to: stateURL, options: .atomic)
        }
    }
}
