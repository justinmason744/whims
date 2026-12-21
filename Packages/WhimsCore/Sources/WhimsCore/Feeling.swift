/// The six feelings offered on a note. Each one has a face and a paint in WhimsUI.
public enum FeelingPreset: String, CaseIterable, Codable, Hashable, Sendable {
    case brave, giddy, lucky, proud, awkward, relieved
}

/// A feeling the person named themselves, drawn with a face and a paint borrowed from the presets.
public struct CustomFeeling: Hashable, Codable, Sendable {
    public static let maxNameLength = 24

    public let name: String
    public let face: FeelingPreset
    public let paint: FeelingPreset

    /// `nil` when the name is blank or longer than `maxNameLength` after trimming.
    public init?(name: String, face: FeelingPreset, paint: FeelingPreset) {
        let trimmed = name.trimmingWhitespace
        guard !trimmed.isEmpty, trimmed.count <= Self.maxNameLength else { return nil }
        self.name = trimmed
        self.face = face
        self.paint = paint
    }

    private enum CodingKeys: String, CodingKey { case name, face, paint }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        guard let feeling = try CustomFeeling(
            name: container.decode(String.self, forKey: .name),
            face: container.decode(FeelingPreset.self, forKey: .face),
            paint: container.decode(FeelingPreset.self, forKey: .paint)
        ) else {
            throw DecodingError.dataCorruptedError(forKey: .name, in: container, debugDescription: "Invalid custom feeling name")
        }
        self = feeling
    }
}

/// An optional one-tap color on a note. Sets the card's paint and the character's face. Never scored.
public enum Feeling: Hashable, Sendable {
    case preset(FeelingPreset)
    case custom(CustomFeeling)

    public var name: String {
        switch self {
        case let .preset(preset): preset.rawValue
        case let .custom(custom): custom.name
        }
    }

    public var face: FeelingPreset {
        switch self {
        case let .preset(preset): preset
        case let .custom(custom): custom.face
        }
    }

    public var paint: FeelingPreset {
        switch self {
        case let .preset(preset): preset
        case let .custom(custom): custom.paint
        }
    }
}

/// Codes a preset as `"brave"` and a custom feeling as `{"name", "face", "paint"}`.
extension Feeling: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let preset = try? container.decode(FeelingPreset.self) {
            self = .preset(preset)
        } else if (try? container.decode(String.self)) != nil {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown feeling")
        } else {
            self = try .custom(container.decode(CustomFeeling.self))
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case let .preset(preset): try container.encode(preset)
        case let .custom(custom): try container.encode(custom)
        }
    }
}

extension String {
    var trimmingWhitespace: String {
        var text = Substring(self)
        while let first = text.first, first.isWhitespace { text.removeFirst() }
        while let last = text.last, last.isWhitespace { text.removeLast() }
        return String(text)
    }
}
