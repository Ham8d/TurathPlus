import Foundation
import AVFoundation

enum ChannelServiceError: LocalizedError {
    case invalidURL
    case invalidResponse(statusCode: Int)
    case invalidStreamURL

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "رابط الـ API غير صالح."
        case .invalidResponse(let statusCode):
            return "فشل الطلب من الخادم (رمز الحالة: \(statusCode))."
        case .invalidStreamURL:
            return "رابط البث المستخرج غير صالح."
        }
    }
}

final class ChannelService {
    private let config: APIConfig
    private let session: URLSession

    init(config: APIConfig = apiConfig, session: URLSession = .shared) {
        self.config = config
        self.session = session
    }

    func fetchChannels(categoryId: String? = nil) async throws -> [Channel] {
        guard let url = config.channelsURL(categoryId: categoryId) else {
            throw ChannelServiceError.invalidURL
        }

        let data = try await performRequest(url: url)
        let decoder = JSONDecoder()

        if let channels = try? decoder.decode([Channel].self, from: data) {
            return channels
        }
        return try decoder.decode(ChannelsWrapperResponse.self, from: data).data
    }

    func fetchStreamURL(channelId: String) async throws -> URL {
        guard let url = config.playerURL(channelId: channelId) else {
            throw ChannelServiceError.invalidURL
        }

        let data = try await performRequest(url: url)
        let response = try JSONDecoder().decode(PlayerResponse.self, from: data)

        guard let streamURL = URL(string: response.streamURL) else {
            throw ChannelServiceError.invalidStreamURL
        }
        return streamURL
    }

    func makeHLSPlayer(streamURL: URL) -> AVPlayer {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
        try? AVAudioSession.sharedInstance().setActive(true)

        let asset = AVURLAsset(
            url: streamURL,
            options: ["AVURLAssetHTTPHeaderFieldsKey": config.headers]
        )
        let playerItem = AVPlayerItem(asset: asset)
        return AVPlayer(playerItem: playerItem)
    }

    private func performRequest(url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        for (key, value) in config.headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ChannelServiceError.invalidResponse(statusCode: -1)
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            throw ChannelServiceError.invalidResponse(statusCode: httpResponse.statusCode)
        }

        return data
    }
}
