import Testing
import WhimsCore
import WhimsData
@testable import Whims

@MainActor
struct TodayModelTests {
    let day = WhimDay(year: 2027, month: 1, day: 10)!

    private func services() async -> Services {
        let backend = await FakeBackend.seededReady(today: day)
        return Services(days: backend, friends: backend, account: backend, schedule: .bundled, photos: PhotoStore())
    }

    @Test func friendsNotesStayLockedUntilDone() async {
        let model = TodayModel()
        await model.load(services(), day: day)
        #expect(model.isDone == false)
        #expect(model.friendDays.count == 5)
        #expect(model.visibleFriendDays.isEmpty)

        await model.holdFinished()
        #expect(model.isDone)
        #expect(model.visibleFriendDays.count == 5)
        #expect(model.sheet == .note)
    }

    /// The feed under today covers the six days before it, newest first, and earlier notes
    /// open only on days you did the whim too.
    @Test func theWeekFeedShowsSixEarlierDays() async {
        let model = TodayModel()
        await model.load(services(), day: day)
        #expect(model.pastDays.map(\.day) == (1 ... 6).map { day.advanced(by: -$0) })
        for feedDay in model.pastDays {
            #expect(feedDay.notesOpen == (feedDay.mine != nil))
        }
        #expect(model.pastDays.contains { !$0.friends.isEmpty })
    }

    /// Feed lines name what each friend did, including friends who did the day's other whim.
    @Test func friendsWhimsResolveForFeedLines() async {
        let model = TodayModel()
        await model.load(services(), day: day)
        let friends = model.pastDays.flatMap(\.friends)
        #expect(friends.allSatisfy { model.whim(for: $0) != nil })
        #expect(Set(friends.compactMap { model.whim(for: $0)?.id }).count > model.pastDays.count)
    }

    @Test func firstNoteSetsTheDefaultAudience() async {
        let model = TodayModel()
        let services = await services()
        await model.load(services, day: day)
        await model.holdFinished()

        await model.save(NoteDraft(line: "Said hi to Waffles"), choosing: .onlyMe)
        #expect(model.today?.note?.audience == .onlyMe)
        #expect(await services.account.account().defaultAudience == .onlyMe)
        #expect(await services.days.record(for: day)?.note?.line == "Said hi to Waffles")
    }

    @Test func undoReopensTheDay() async {
        let model = TodayModel()
        await model.load(services(), day: day)
        await model.holdFinished()
        await model.undoDone()
        #expect(model.isDone == false)
        #expect(model.visibleFriendDays.isEmpty)
    }
}
