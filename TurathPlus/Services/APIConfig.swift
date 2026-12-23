import Foundation

struct APIConfig {
    var BASE_URL: String = "https://example.com/api"
    var CATEGORY_ID: String = "1"
    var CHANNELS_ENDPOINT: String = "/categories/{categoryId}/channels"
    var PLAYER_ENDPOINT: String = "/tvplayer/{channelId}"
    var REFERER_URL: String = "https://example.com/"
    var ORIGIN_URL: String = "https://example.com"

    /// الـ Headers المشتركة لطلبات الـ API ولمشغل البث HLS
    var headers: [String: String] {
        [
            "Referer": REFERER_URL,
            "Origin": ORIGIN_URL
        ]
    }

    func channelsURL(categoryId: String? = nil) -> URL? {
        let targetCategory = categoryId ?? CATEGORY_ID
        let encodedId = targetCategory.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? targetCategory
        let path = CHANNELS_ENDPOINT.replacingOccurrences(of: "{categoryId}", with: encodedId)
        return buildURL(path: path)
    }

    func playerURL(channelId: String) -> URL? {
        let encodedId = channelId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? channelId
        let path = PLAYER_ENDPOINT.replacingOccurrences(of: "{channelId}", with: encodedId)
        return buildURL(path: path)
    }

    private func buildURL(path: String) -> URL? {
        let cleanBase = BASE_URL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let cleanPath = path.hasPrefix("/") ? path : "/\(path)"
        return URL(string: cleanBase + cleanPath)
    }
}

/// نسخة افتراضية قابلة للتعديل من مكان واحد في التطبيق
var apiConfig = APIConfig()
