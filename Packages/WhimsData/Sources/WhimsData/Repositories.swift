import Foundation
import WhimsCore

/// Your own days: done facts and notes. Saves are local first; a live implementation syncs them.
public protocol DayRepository: Sendable {
    func record(for day: WhimDay) async -> DayRecord?
    func records(from start: WhimDay, through end: WhimDay) async -> [DayRecord]
    func markDone(_ done: Done) async throws
    /// Adds or replaces the note for its day. The day must be done.
    func save(_ note: Note) async throws
    func deleteNote(on day: WhimDay) async throws
    /// "I didn't do it": removes the done fact and its note.
    func undoDone(on day: WhimDay) async throws
}

/// Friends, their days and requests.
public protocol FriendsRepository: Sendable {
    /// Friends who are done on `day`, newest first. Notes are only included for audience Friends.
    /// Whether they may be read yet is the caller's call (`FriendNoteVisibility`).
    func friendDays(on day: WhimDay) async throws -> [FriendDay]
    /// One friend's shared days, newest first.
    func days(of person: Person.ID, from start: WhimDay, through end: WhimDay) async throws -> [FriendDay]
    func nice(_ id: FriendDay.ID, on: Bool) async throws
    func friends() async throws -> [Person]
    func requests() async throws -> [FriendRequest]
    func answer(_ id: FriendRequest.ID, accept: Bool) async throws
    func remove(_ id: Person.ID) async throws
}

/// The account: who you are and what you chose.
public protocol AccountService: Sendable {
    func account() async -> Account
    func signIn(with provider: SignInProvider) async throws
    func setDefaultAudience(_ audience: Audience) async throws
    func setNotifications(_ settings: NotificationSettings) async throws
    func setName(_ name: String) async throws
    func setAvatar(_ avatar: ImageRef) async throws
    func setMuted(_ id: Person.ID, muted: Bool) async throws
    func block(_ person: Person) async throws
    func unblock(_ id: Person.ID) async throws
    /// Joining through this link makes a friendship right away (ADR 0003).
    func inviteLink() async -> URL
    /// Scanning this code makes a friend request (ADR 0003).
    func codeLink() async -> URL
    func signOut() async throws
    func deleteAccount() async throws
}

public enum RepositoryError: Error, Equatable, Sendable {
    case notDone
    case notFound
}
