import Foundation
import WhimsCore

/// Someone on Whims: you or a friend.
public struct Person: Identifiable, Hashable, Codable, Sendable {
    public struct ID: Hashable, Codable, Sendable {
        public let rawValue: String
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public let id: ID
    public var name: String
    public var avatar: ImageRef

    public init(id: ID, name: String, avatar: ImageRef) {
        self.id = id
        self.name = name
        self.avatar = avatar
    }
}

/// Your done fact for a day, with the note if you added one.
public struct DayRecord: Hashable, Sendable {
    public let done: Done
    public let note: Note?

    public init(done: Done, note: Note?) {
        self.done = done
        self.note = note
    }

    public var day: WhimDay { done.day }
}

/// A friend's done fact for a day, with their note if they shared one with friends.
public struct FriendDay: Identifiable, Hashable, Sendable {
    public struct ID: Hashable, Sendable {
        public let rawValue: String
        public init(_ rawValue: String) { self.rawValue = rawValue }
    }

    public let id: ID
    public let person: Person
    public let done: Done
    public let note: Note?
    public var isNicedByMe: Bool

    public init(person: Person, done: Done, note: Note?, isNicedByMe: Bool = false) {
        id = ID("\(person.id.rawValue)/\(done.day)")
        self.person = person
        self.done = done
        self.note = note
        self.isNicedByMe = isNicedByMe
    }

    public var day: WhimDay { done.day }
}

/// Someone who scanned your code and wants to be friends.
public struct FriendRequest: Identifiable, Hashable, Sendable {
    public struct ID: Hashable, Sendable {
        public let rawValue: UUID
        public init(_ rawValue: UUID = UUID()) { self.rawValue = rawValue }
    }

    public let id: ID
    public let from: Person
    public let createdAt: Date

    public init(id: ID = ID(), from: Person, createdAt: Date) {
        self.id = id
        self.from = from
        self.createdAt = createdAt
    }
}

/// When the daily whim notification comes, and which other pings are on.
public struct NotificationSettings: Hashable, Codable, Sendable {
    /// Minutes after midnight.
    public var dailyWhimMinute: Int
    public var friendsDone: Bool
    public var nices: Bool

    public init(dailyWhimMinute: Int = 8 * 60, friendsDone: Bool = true, nices: Bool = true) {
        self.dailyWhimMinute = dailyWhimMinute
        self.friendsDone = friendsDone
        self.nices = nices
    }
}

/// The signed-in person and their choices.
public struct Account: Hashable, Sendable {
    public var me: Person
    /// `nil` until the first note asks "Who sees this note?".
    public var defaultAudience: Audience?
    public var notifications: NotificationSettings
    public var isSignedIn: Bool
    public var muted: Set<Person.ID>
    public var blocked: [Person]

    public init(
        me: Person,
        defaultAudience: Audience? = nil,
        notifications: NotificationSettings = NotificationSettings(),
        isSignedIn: Bool = false,
        muted: Set<Person.ID> = [],
        blocked: [Person] = []
    ) {
        self.me = me
        self.defaultAudience = defaultAudience
        self.notifications = notifications
        self.isSignedIn = isSignedIn
        self.muted = muted
        self.blocked = blocked
    }
}

/// How someone signs in. Apple and Google only (ADR 0004).
public enum SignInProvider: String, CaseIterable, Sendable {
    case apple, google
}
