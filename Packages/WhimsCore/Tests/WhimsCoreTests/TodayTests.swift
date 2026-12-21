import Foundation
import Testing
import WhimsCore

@Suite("Today")
struct TodayTests {
    let daily = Schedule.bundled.dailyWhims(for: WhimDay(year: 2027, month: 1, day: 3)!)
    let doneAt = Date(timeIntervalSince1970: 1_800_000_000)

    func note(on day: WhimDay) throws -> Note {
        try NoteDraft(line: "Biscuit").makeNote(id: Note.ID(), day: day, defaultAudience: .friends)
    }

    @Test func startsOpenOnTheMainWhimWithFriendsLocked() {
        let today = Today(daily)
        #expect(today.day == daily.day)
        #expect(today.whim == daily.main)
        #expect(today.canSwitch)
        #expect(!today.isDone)
        #expect(!today.friendsUnlocked)
    }

    @Test func switchesFreelyBetweenTheTwoWhims() throws {
        var today = Today(daily)
        try today.switchWhim()
        #expect(today.whim == daily.other)
        try today.switchWhim()
        #expect(today.whim == daily.main)
    }

    @Test func doneNeedsNoNoteAndUnlocksFriends() throws {
        var today = Today(daily)
        try today.markDone(at: doneAt)
        #expect(today.isDone)
        #expect(today.note == nil)
        #expect(today.friendsUnlocked)
        #expect(today.done == Done(day: daily.day, whimID: daily.main.id, at: doneAt))
    }

    @Test func doneLocksTheChoice() throws {
        var today = Today(daily)
        try today.switchWhim()
        try today.markDone(at: doneAt)
        #expect(today.whim == daily.other)
        #expect(today.done?.whimID == daily.other.id)
        #expect(!today.canSwitch)
        #expect(throws: TodayError.alreadyDone) { try today.switchWhim() }
        #expect(throws: TodayError.alreadyDone) { try today.markDone(at: doneAt) }
    }

    @Test func aNoteNeedsDone() throws {
        var today = Today(daily)
        let note = try note(on: daily.day)
        #expect(throws: TodayError.notDone) { try today.setNote(note) }
    }

    @Test func addEditAndDeleteANoteKeepsTheDayDone() throws {
        var today = Today(daily)
        try today.markDone(at: doneAt)
        let first = try note(on: daily.day)
        try today.setNote(first)
        #expect(today.note == first)
        let second = try note(on: daily.day)
        try today.setNote(second)
        #expect(today.note == second)
        try today.setNote(nil)
        #expect(today.note == nil)
        #expect(today.isDone)
        #expect(today.friendsUnlocked)
    }

    @Test func aNoteMustBelongToThisDay() throws {
        var today = Today(daily)
        try today.markDone(at: doneAt)
        #expect(throws: TodayError.wrongDay) { try today.setNote(note(on: daily.day.next)) }
    }

    @Test func undoWithinTenMinutesReopensOnTheSameWhimAndClearsTheNote() throws {
        var today = Today(daily)
        try today.switchWhim()
        try today.markDone(at: doneAt)
        try today.setNote(note(on: daily.day))
        try today.undoDone(at: doneAt.addingTimeInterval(10 * 60))
        #expect(!today.isDone)
        #expect(today.note == nil)
        #expect(today.whim == daily.other)
        #expect(today.canSwitch)
        #expect(!today.friendsUnlocked)
    }

    @Test func undoAfterTenMinutesIsRefused() throws {
        var today = Today(daily)
        try today.markDone(at: doneAt)
        #expect(throws: TodayError.undoWindowClosed) { try today.undoDone(at: doneAt.addingTimeInterval(10 * 60 + 1)) }
        #expect(today.isDone)
        #expect(!today.canUndo(at: doneAt.addingTimeInterval(601)))
        #expect(today.canUndo(at: doneAt.addingTimeInterval(599)))
    }

    @Test func undoWhenOpenIsRefused() {
        var today = Today(daily)
        #expect(throws: TodayError.notDone) { try today.undoDone(at: doneAt) }
    }

    @Test func restoresASavedDayOnTheWhimThatWasDone() throws {
        let done = Done(day: daily.day, whimID: daily.other.id, at: doneAt)
        let note = try note(on: daily.day)
        let today = try Today(daily, done: done, note: note)
        #expect(today.whim == daily.other)
        #expect(today.note == note)
        #expect(today.isDone)
    }

    @Test func restoringRejectsMismatchedRecords() throws {
        let strangerWhim = Done(day: daily.day, whimID: Whim.ID("not-today"), at: doneAt)
        #expect(throws: TodayError.wrongWhim) { try Today(daily, done: strangerWhim, note: nil) }
        let otherDay = Done(day: daily.day.next, whimID: daily.main.id, at: doneAt)
        #expect(throws: TodayError.wrongDay) { try Today(daily, done: otherDay, note: nil) }
        let orphanNote = try note(on: daily.day)
        #expect(throws: TodayError.notDone) { try Today(daily, done: nil, note: orphanNote) }
    }
}

@Suite("Friend note visibility")
struct FriendNoteVisibilityTests {
    let daily = Schedule.bundled.dailyWhims(for: WhimDay(year: 2027, month: 1, day: 3)!)

    @Test func blurredPreviewBeforeYouAreDone() {
        let viewer = Today(daily)
        #expect(FriendNoteVisibility(noteDay: daily.day, audience: .friends, viewer: viewer) == .preview)
    }

    @Test func visibleOnceYouAreDoneEvenWithoutANote() throws {
        var viewer = Today(daily)
        try viewer.markDone(at: .now)
        #expect(FriendNoteVisibility(noteDay: daily.day, audience: .friends, viewer: viewer) == .visible)
    }

    @Test func onlyMeNotesAreNeverShown() throws {
        var viewer = Today(daily)
        #expect(FriendNoteVisibility(noteDay: daily.day, audience: .onlyMe, viewer: viewer) == .hidden)
        try viewer.markDone(at: .now)
        #expect(FriendNoteVisibility(noteDay: daily.day, audience: .onlyMe, viewer: viewer) == .hidden)
    }

    @Test func notesFromAnotherWhimDayAreHidden() throws {
        var viewer = Today(daily)
        try viewer.markDone(at: .now)
        #expect(FriendNoteVisibility(noteDay: daily.day.previous, audience: .friends, viewer: viewer) == .hidden)
        #expect(FriendNoteVisibility(noteDay: daily.day.next, audience: .friends, viewer: viewer) == .hidden)
    }

    @Test func undoingDoneLocksFriendsAgain() throws {
        var viewer = Today(daily)
        let at = Date.now
        try viewer.markDone(at: at)
        try viewer.undoDone(at: at)
        #expect(FriendNoteVisibility(noteDay: daily.day, audience: .friends, viewer: viewer) == .preview)
    }
}
