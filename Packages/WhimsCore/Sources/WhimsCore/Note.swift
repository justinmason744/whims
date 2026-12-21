import Foundation

/// Who can see a note.
public enum Audience: String, Codable, CaseIterable, Hashable, Sendable {
    case friends, onlyMe
}

/// A reference to a photo stored by the data layer (a local file name or a storage path).
public struct ImageRef: Hashable, Codable, Sendable {
    public let rawValue: String
    public init(_ rawValue: String) { self.rawValue = rawValue }
    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

/// The fact that a day's whim was done. Exists with or without a note.
public struct Done: Hashable, Codable, Sendable {
    public let day: WhimDay
    public let whimID: Whim.ID
    public let at: Date

    public init(day: WhimDay, whimID: Whim.ID, at: Date) {
        self.day = day
        self.whimID = whimID
        self.at = at
    }
}

/// The optional photo and one line added after you're done.
public struct Note: Identifiable, Hashable, Codable, Sendable {
    public struct ID: Hashable, Codable, Sendable {
        public let rawValue: UUID
        public init(_ rawValue: UUID = UUID()) { self.rawValue = rawValue }
        public init(from decoder: any Decoder) throws {
            rawValue = try decoder.singleValueContainer().decode(UUID.self)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }
    }

    public enum Media: Hashable, Codable, Sendable {
        case photo(ImageRef)
        /// No photo: the auto-made card stands in.
        case card
    }

    public enum Delivery: String, Codable, Hashable, Sendable {
        case local, sending, sent, failed
    }

    public let id: ID
    public let day: WhimDay
    public let media: Media
    public let line: String?
    public let feeling: Feeling?
    public let audience: Audience
    public var delivery: Delivery

    public init(id: ID, day: WhimDay, media: Media, line: String?, feeling: Feeling?, audience: Audience, delivery: Delivery = .local) {
        self.id = id
        self.day = day
        self.media = media
        self.line = line
        self.feeling = feeling
        self.audience = audience
        self.delivery = delivery
    }

    public var photo: ImageRef? {
        if case let .photo(ref) = media { ref } else { nil }
    }

    /// A photo or some words: something worth showing as a post, not just a feeling.
    public var hasContent: Bool {
        photo != nil || !(line ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

/// What the note sheet edits: photo, line, feeling, and an optional per-note audience.
public struct NoteDraft: Hashable, Sendable {
    public static let maxLineLength = 140

    public enum Invalid: Error, Equatable, Sendable {
        case empty
        case lineTooLong
        /// No default audience yet and no override: ask first.
        case audienceNotChosen
    }

    public var photo: ImageRef?
    public var line: String
    public var feeling: Feeling?
    /// Changes the audience for this note only; the account default stays as it is.
    public var audienceOverride: Audience?

    public init(photo: ImageRef? = nil, line: String = "", feeling: Feeling? = nil, audienceOverride: Audience? = nil) {
        self.photo = photo
        self.line = line
        self.feeling = feeling
        self.audienceOverride = audienceOverride
    }

    /// A draft for editing an existing note. Keeps that note's audience.
    public init(editing note: Note) {
        self.init(photo: note.photo, line: note.line ?? "", feeling: note.feeling, audienceOverride: note.audience)
    }

    public var isEmpty: Bool { photo == nil && normalizedLine == nil && feeling == nil }

    /// True when saving needs the one-time "Friends or Only me" question first.
    public func needsAudienceAsk(defaultAudience: Audience?) -> Bool {
        audienceOverride == nil && defaultAudience == nil
    }

    public func makeNote(id: Note.ID, day: WhimDay, defaultAudience: Audience?) throws(Invalid) -> Note {
        guard !isEmpty else { throw .empty }
        let line = normalizedLine
        if let line, line.count > Self.maxLineLength { throw .lineTooLong }
        guard let audience = audienceOverride ?? defaultAudience else { throw .audienceNotChosen }
        return Note(
            id: id,
            day: day,
            media: photo.map(Note.Media.photo) ?? .card,
            line: line,
            feeling: feeling,
            audience: audience
        )
    }

    /// Trimmed, with runs of whitespace and line breaks collapsed to single spaces; `nil` if blank.
    private var normalizedLine: String? {
        let words = line.split(whereSeparator: \.isWhitespace)
        return words.isEmpty ? nil : words.joined(separator: " ")
    }
}
