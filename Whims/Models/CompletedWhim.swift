import Foundation

enum Feeling: String, Codable, CaseIterable {
    case good
    case great
    case calm
    case grateful
    case hype
    case hopeful

    var emoji: String {
        switch self {
        case .good: return "\u{1F642}"      // 🙂
        case .great: return "\u{1F601}"     // 😁
        case .calm: return "\u{1F60C}"      // 😌
        case .grateful: return "\u{1F64F}"  // 🙏
        case .hype: return "\u{26A1}"       // ⚡
        case .hopeful: return "\u{1F31F}"   // 🌟
        }
    }

    var label: String {
        switch self {
        case .good: return "Good"
        case .great: return "Great"
        case .calm: return "Calm"
        case .grateful: return "Grateful"
        case .hype: return "Hype"
        case .hopeful: return "Hopeful"
        }
    }

    var cardLabel: String {
        switch self {
        case .good: return "Pretty freaking good."
        case .great: return "Amazing!"
        case .calm: return "Calm."
        case .grateful: return "Grateful."
        case .hype: return "Hyped!"
        case .hopeful: return "Hopeful."
        }
    }

    static let all: [Feeling] = [.good, .great, .calm, .grateful, .hype, .hopeful]
}

enum WhimMedia: Codable, Hashable {
    case photo(filename: String)
    case sketch(filename: String)
}

struct CompletedWhim: Identifiable, Hashable {
    let id: UUID
    let whimId: String
    let date: Date
    var feeling: Feeling?
    var reactionEmoji: String? = nil
    var note: String?
    var media: WhimMedia?
    var isFavorite: Bool = false
}

// MARK: - Codable (backwards-compatible with old photoFilename JSON)

extension CompletedWhim: Codable {
    private enum CodingKeys: String, CodingKey {
        case id, whimId, date, feeling, reactionEmoji, note, media, photoFilename, isFavorite
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        whimId = try c.decode(String.self, forKey: .whimId)
        date = try c.decode(Date.self, forKey: .date)
        feeling = try c.decodeIfPresent(Feeling.self, forKey: .feeling)
        reactionEmoji = try c.decodeIfPresent(String.self, forKey: .reactionEmoji)
        note = try c.decodeIfPresent(String.self, forKey: .note)
        isFavorite = try c.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false

        // New format first, then fall back to legacy photoFilename
        if let m = try c.decodeIfPresent(WhimMedia.self, forKey: .media) {
            media = m
        } else if let filename = try c.decodeIfPresent(String.self, forKey: .photoFilename) {
            media = .photo(filename: filename)
        } else {
            media = nil
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(whimId, forKey: .whimId)
        try c.encode(date, forKey: .date)
        try c.encodeIfPresent(feeling, forKey: .feeling)
        try c.encodeIfPresent(reactionEmoji, forKey: .reactionEmoji)
        try c.encodeIfPresent(note, forKey: .note)
        try c.encodeIfPresent(media, forKey: .media)
        try c.encode(isFavorite, forKey: .isFavorite)
    }
}
