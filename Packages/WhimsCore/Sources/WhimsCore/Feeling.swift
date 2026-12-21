/// The six feelings offered on a note. Each one has a face and a paint in WhimsUI.
public enum FeelingPreset: String, CaseIterable, Codable, Hashable, Sendable {
    case brave, giddy, lucky, proud, awkward, relieved
}

/// A color as stored with a note: sRGB components, 0...1.
public struct FeelingColor: Hashable, Codable, Sendable {
    public let red: Double
    public let green: Double
    public let blue: Double

    public init(red: Double, green: Double, blue: Double) {
        self.red = min(max(red, 0), 1)
        self.green = min(max(green, 0), 1)
        self.blue = min(max(blue, 0), 1)
    }
}

/// A point of a hand-drawn face, in a unit square centered on the face (-0.5...0.5).
public struct FacePoint: Hashable, Codable, Sendable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

/// How a custom feeling's character looks. Anything left `nil` falls back to the borrowed presets.
public struct FeelingLook: Hashable, Codable, Sendable {
    public enum Face: Hashable, Codable, Sendable {
        /// One of the character faces, by name (WhimsUI's `Expression`).
        case expression(String)
        /// Strokes the person drew.
        case drawn([[FacePoint]])
    }

    public var face: Face?
    public var paint: FeelingColor?
    public var line: FeelingColor?
    /// Draw the feeling in another kind's outline.
    public var outline: Kind?

    public init(face: Face? = nil, paint: FeelingColor? = nil, line: FeelingColor? = nil, outline: Kind? = nil) {
        self.face = face
        self.paint = paint
        self.line = line
        self.outline = outline
    }
}

/// A feeling the person named and made themselves: a face (picked or drawn), a paint, a line and an outline.
public struct CustomFeeling: Hashable, Codable, Sendable {
    public static let maxNameLength = 24

    public let name: String
    /// The closest preset face, for places that show only presets.
    public let face: FeelingPreset
    /// The closest preset paint, for text colors and older versions.
    public let paint: FeelingPreset
    public let look: FeelingLook

    /// `nil` when the name is blank or longer than `maxNameLength` after trimming.
    public init?(name: String, face: FeelingPreset, paint: FeelingPreset, look: FeelingLook = FeelingLook()) {
        let trimmed = name.trimmingWhitespace
        guard !trimmed.isEmpty, trimmed.count <= Self.maxNameLength else { return nil }
        self.name = trimmed
        self.face = face
        self.paint = paint
        self.look = look
    }

    private enum CodingKeys: String, CodingKey { case name, face, paint, look }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        guard let feeling = try CustomFeeling(
            name: container.decode(String.self, forKey: .name),
            face: container.decode(FeelingPreset.self, forKey: .face),
            paint: container.decode(FeelingPreset.self, forKey: .paint),
            look: container.decodeIfPresent(FeelingLook.self, forKey: .look) ?? FeelingLook()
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
