import Foundation
import Testing
import WhimsCore
@testable import WhimsData

struct FakeBackendTests {
    let today = WhimDay(year: 2027, month: 1, day: 10)!

    @Test func seedHasHistoryButLeavesTodayOpen() async {
        let backend = await FakeBackend.seededReady(today: today)
        #expect(await backend.record(for: today) == nil)
        #expect(await backend.records(from: today.advanced(by: -30), through: today).count > 5)
        #expect(await backend.friendDays(on: today).count == 5)
        #expect(await backend.requests().count == 1)
    }

    @Test func noteNeedsDone() async throws {
        let backend = FakeBackend()
        let note = Note(id: .init(), day: today, media: .card, line: "Hi", feeling: nil, audience: .friends)
        await #expect(throws: RepositoryError.notDone) { try await backend.save(note) }

        let daily = Schedule.bundled.dailyWhims(for: today)
        await backend.markDone(Done(day: today, whimID: daily.main.id, at: .now))
        try await backend.save(note)
        #expect(await backend.record(for: today)?.note?.line == "Hi")
        #expect(await backend.record(for: today)?.note?.delivery == .sent)
    }

    @Test func acceptingARequestMakesAFriend() async throws {
        let backend = await FakeBackend.seededReady(today: today)
        let request = try #require(await backend.requests().first)
        try await backend.answer(request.id, accept: true)
        #expect(await backend.friends().contains(FakeBackend.priya))
        #expect(await backend.requests().isEmpty)
    }

    @Test func mutedFriendsDropOutOfToday() async {
        let backend = await FakeBackend.seededReady(today: today)
        await backend.setMuted(FakeBackend.maya.id, muted: true)
        #expect(await !backend.friendDays(on: today).contains { $0.person == FakeBackend.maya })
    }
}
