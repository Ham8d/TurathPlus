import Foundation

struct Channel: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let logoURL: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case logoURL = "logo"
    }

    init(id: String, name: String, logoURL: String? = nil) {
        self.id = id
        self.name = name
        self.logoURL = logoURL
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let stringId = try? container.decode(String.self, forKey: .id) {
            self.id = stringId
        } else {
            let intId = try container.decode(Int.self, forKey: .id)
            self.id = String(intId)
        }
        self.name = try container.decode(String.self, forKey: .name)
        self.logoURL = try container.decodeIfPresent(String.self, forKey: .logoURL)
    }
}

struct ChannelsWrapperResponse: Codable {
    let data: [Channel]
}

struct PlayerResponse: Codable {
    let streamURL: String

    enum CodingKeys: String, CodingKey {
        case streamURL = "stream_url"
    }
}
