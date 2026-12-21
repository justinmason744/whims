import Foundation

public enum TodayError: Error, Equatable, Sendable {
    case alreadyDone
    case notDone
    case undoWindowClosed
    case wrongDay
    case wrongWhim
}

/// The state of the current whim day.
///
/// ```
/// open(choice) --switchWhim--> open(choice.toggled)
/// open(choice) --markDone----> done(note: nil)
/// done         --setNote-----> done(note: Note?)
/// done         --undoDone----> open(same choice)   within 10 minutes, clears the note
/// ```
public enum Today: Hashable, Sendable {
    case open(DailyWhims, choice: Choice)
    case done(DailyWhims, Done, note: Note?)

    /// How long after done "I didn't do it" is still offered.
    public static let undoWindow: TimeInterval = 10 * 60

    /// A fresh day, showing the main whim.
    public init(_ daily: DailyWhims) {
        self = .open(daily, choice: .main)
    }

    /// Restores a saved day. The done record must be for one of this day's whims, and a note needs done.
    public init(_ daily: DailyWhims, done: Done?, note: Note?) throws(TodayError) {
        guard let done else {
            guard note == nil else { throw .notDone }
            self = .open(daily, choice: .main)
            return
        }
        guard done.day == daily.day, note.map({ $0.day == daily.day }) ?? true else { throw .wrongDay }
        guard Self.choice(of: done.whimID, in: daily) != nil else { throw .wrongWhim }
        self = .done(daily, done, note: note)
    }

    public var daily: DailyWhims {
        switch self {
        case let .open(daily, _), let .done(daily, _, _): daily
        }
    }

    public var day: WhimDay { daily.day }

    /// The whim showing now, or the one that was done.
    public var whim: Whim { daily.whim(for: choice) }

    public var done: Done? {
        if case let .done(_, done, _) = self { done } else { nil }
    }

    public var note: Note? {
        if case let .done(_, _, note) = self { note } else { nil }
    }

    public var isDone: Bool { done != nil }

    /// Friends' notes for today open once you're done, note or not.
    public var friendsUnlocked: Bool { isDone }

    public var canSwitch: Bool { !isDone }

    public func canUndo(at now: Date) -> Bool {
        guard let done else { return false }
        return now.timeIntervalSince(done.at) <= Self.undoWindow
    }

    public mutating func switchWhim() throws(TodayError) {
        guard case let .open(daily, choice) = self else { throw .alreadyDone }
        self = .open(daily, choice: choice.toggled)
    }

    public mutating func markDone(at now: Date) throws(TodayError) {
        guard case let .open(daily, choice) = self else { throw .alreadyDone }
        self = .done(daily, Done(day: daily.day, whimID: daily.whim(for: choice).id, at: now), note: nil)
    }

    /// Adds, replaces or (with `nil`) deletes the note. The day stays done.
    public mutating func setNote(_ note: Note?) throws(TodayError) {
        guard case let .done(daily, done, _) = self else { throw .notDone }
        if let note, note.day != daily.day { throw .wrongDay }
        self = .done(daily, done, note: note)
    }

    /// "I didn't do it": back to open on the same whim, note removed.
    public mutating func undoDone(at now: Date) throws(TodayError) {
        guard case let .done(daily, done, _) = self else { throw .notDone }
        guard canUndo(at: now) else { throw .undoWindowClosed }
        self = .open(daily, choice: Self.choice(of: done.whimID, in: daily) ?? .main)
    }

    private var choice: Choice {
        switch self {
        case let .open(_, choice): choice
        case let .done(daily, done, _): Self.choice(of: done.whimID, in: daily) ?? .main
        }
    }

    private static func choice(of id: Whim.ID, in daily: DailyWhims) -> Choice? {
        if id == daily.main.id { .main } else if id == daily.other.id { .other } else { nil }
    }
}

/// How a friend's note shows to you. Mirrors the server rule (ADR 0002): a friend's note
/// is readable only for the same whim day, only with audience Friends, and only once you're done.
public enum FriendNoteVisibility: Hashable, Sendable {
    /// Not shown at all.
    case hidden
    /// Shown blurred on Today; tapping it does nothing but shake.
    case preview
    /// Shown in Friends today.
    case visible

    public init(noteDay: WhimDay, audience: Audience, viewer: Today) {
        guard audience == .friends, noteDay == viewer.day else {
            self = .hidden
            return
        }
        self = viewer.friendsUnlocked ? .visible : .preview
    }
}
