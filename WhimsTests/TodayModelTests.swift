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
        #expect(model.friendDays.count == 3)
        #expect(model.visibleFriendDays.isEmpty)

        await model.holdFinished()
        #expect(model.isDone)
        #expect(model.visibleFriendDays.count == 3)
        #expect(model.sheet == .note)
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
