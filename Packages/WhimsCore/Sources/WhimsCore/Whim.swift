/// One of the five families a whim belongs to. Each kind has one character in WhimsUI.
public enum Kind: String, CaseIterable, Codable, Hashable, Sendable {
    case reachOut, sayIt, stranger, share, wander
}

/// A small dare that makes someone's day, including yours.
public struct Whim: Identifiable, Hashable, Codable, Sendable {
    public struct ID: Hashable, Codable, Sendable, CustomStringConvertible {
        public let rawValue: String
        public init(_ rawValue: String) { self.rawValue = rawValue }
        public init(from decoder: any Decoder) throws {
            rawValue = try decoder.singleValueContainer().decode(String.self)
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }

        public var description: String { rawValue }
    }

    public let id: ID
    public let text: String
    public let kind: Kind
    /// The note's placeholder line, such as "Whose pet was it?".
    public let linePrompt: String
    /// What someone did, for a feed line after a name: "complimented a stranger".
    public let done: String

    public init(id: ID, text: String, kind: Kind, linePrompt: String, done: String = "") {
        self.id = id
        self.text = text
        self.kind = kind
        self.linePrompt = linePrompt
        self.done = done.isEmpty ? "did today's whim" : done
    }
}

/// Which of the day's two whims is showing.
public enum Choice: String, Codable, Hashable, Sendable {
    case main, other

    public var toggled: Choice { self == .main ? .other : .main }
}

/// The day's shared whim and its same-kind other whim. On Stranger days the other is the gentler one.
public struct DailyWhims: Hashable, Codable, Sendable {
    public let day: WhimDay
    public let main: Whim
    public let other: Whim

    public init(day: WhimDay, main: Whim, other: Whim) {
        self.day = day
        self.main = main
        self.other = other
    }

    public func whim(for choice: Choice) -> Whim {
        choice == .main ? main : other
    }
}
