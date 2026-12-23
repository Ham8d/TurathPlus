import Foundation

enum M3UParser {
    /// Parses a standard `#EXTM3U` playlist supplied by the user.
    static func parse(_ content: String) -> (items: [MediaItem], categories: [MediaCategory]) {
        let lines = content.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var items: [MediaItem] = []
        var categorySet: [String: MediaCategory] = [:]
        var pendingTitle: String?
        var pendingGroup: String = "عام"
        var pendingLogo: URL?
        var pendingKind: MediaKind = .live
        var index = 0

        for line in lines {
            if line.hasPrefix("#EXTINF") {
                pendingGroup = extractAttribute("group-title", in: line) ?? "عام"
                if let logoStr = extractAttribute("tvg-logo", in: line) {
                    pendingLogo = URL(string: logoStr)
                } else {
                    pendingLogo = nil
                }

                if let commaIndex = line.lastIndex(of: ",") {
                    pendingTitle = String(line[line.index(after: commaIndex)...])
                        .trimmingCharacters(in: .whitespaces)
                } else {
                    pendingTitle = "عنصر \(index + 1)"
                }

                pendingKind = inferKind(from: pendingGroup)
            } else if !line.hasPrefix("#"), let url = URL(string: line) {
                let title = pendingTitle ?? url.deletingPathExtension().lastPathComponent
                let ext = url.pathExtension.lowercased()
                let kind: MediaKind = (ext == "mp4" || ext == "mkv" || ext == "mov") ? .movie : pendingKind
                let catID = "\(kind.rawValue)-\(pendingGroup)"

                if categorySet[catID] == nil {
                    categorySet[catID] = MediaCategory(
                        id: catID,
                        name: pendingGroup,
                        kind: kind,
                        sortOrder: categorySet.count
                    )
                }

                items.append(MediaItem(
                    id: "m3u-\(index)-\(abs(url.absoluteString.hashValue))",
                    kind: kind,
                    title: title,
                    year: nil,
                    rating: nil,
                    genre: pendingGroup,
                    categoryIDs: [catID],
                    posterURL: pendingLogo,
                    streamURL: url,
                    trailerURL: nil,
                    plot: nil,
                    cast: nil,
                    director: nil,
                    addedAt: Date(),
                    seasons: []
                ))

                index += 1
                pendingTitle = nil
                pendingLogo = nil
                pendingGroup = "عام"
                pendingKind = .live
            }
        }

        let categories = categorySet.values.sorted { $0.sortOrder < $1.sortOrder }
        return (items, categories)
    }

    private static func extractAttribute(_ name: String, in line: String) -> String? {
        let token = "\(name)=\""
        guard let startRange = line.range(of: token) else { return nil }
        let rest = line[startRange.upperBound...]
        guard let endQuote = rest.firstIndex(of: "\"") else { return nil }
        let value = String(rest[..<endQuote]).trimmingCharacters(in: .whitespaces)
        return value.isEmpty ? nil : value
    }

    private static func inferKind(from group: String) -> MediaKind {
        let lower = group.lowercased()
        if lower.contains("مسلسل") || lower.contains("series") || lower.contains("show") {
            return .series
        }
        if lower.contains("فيلم") || lower.contains("أفلام") || lower.contains("movie") || lower.contains("vod") {
            return .movie
        }
        return .live
    }
}
