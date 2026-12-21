import Testing
import WhimsCore

@Suite("Ask policy")
struct AskPolicyTests {
    let day1 = WhimDay(year: 2027, month: 1, day: 1)!

    /// A brand-new, signed-out person who skipped the widget in onboarding. They joined from a
    /// friend's invite, so the invite ask stays out of the way unless a test says otherwise.
    func newcomer(doneOn days: [WhimDay], today: WhimDay, hasFriends: Bool = true) -> AskState {
        AskState(
            today: today,
            doneDays: Set(days),
            isSignedIn: false,
            notificationsUndecided: true,
            widgetSkippedInOnboarding: true,
            hasWidget: false,
            hasFriends: hasFriends
        )
    }

    @Test func invitesAFriendRightAfterTheFirstWhimWhenAlone() {
        var state = newcomer(doneOn: [day1], today: day1, hasFriends: false)
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == .invite)
        state.asked[.invite] = day1
        let day2 = day1.next
        state.today = day2
        state.doneDays.insert(day2)
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == .signIn)
    }

    @Test func noInviteAskForPeopleWhoAlreadyHaveFriends() {
        let state = newcomer(doneOn: [day1], today: day1)
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == .signIn)
    }

    @Test func neverAsksAtLaunch() {
        let state = newcomer(doneOn: [day1], today: day1)
        #expect(AskPolicy.ask(at: .appLaunch, given: state) == nil)
    }

    @Test func nothingBeforeTheFirstDone() {
        let state = newcomer(doneOn: [], today: day1)
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == nil)
    }

    @Test func fullSequenceSpreadsOneAskPerDoneDay() {
        let day2 = day1.next, day3 = day1.advanced(by: 3), day4 = day1.advanced(by: 4)
        var state = newcomer(doneOn: [day1], today: day1)
        var shown: [Ask?] = []
        for (today, done) in [(day1, [day1]), (day2, [day1, day2]), (day3, [day1, day2, day3]), (day4, [day1, day2, day3, day4])] {
            state.today = today
            state.doneDays = Set(done)
            let ask = AskPolicy.ask(at: .doneFlowFinished, given: state)
            if let ask { state.asked[ask] = today }
            shown.append(ask)
        }
        #expect(shown == [.signIn, .notifications, .widget, nil])
    }

    @Test func atMostOneAskPerDay() {
        var state = newcomer(doneOn: [day1, day1.next], today: day1.next)
        state.asked[.signIn] = day1.next
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == nil)
    }

    @Test func signedInPeopleGetTheNotificationAskOnTheirSecondDoneDay() {
        var state = newcomer(doneOn: [day1], today: day1)
        state.isSignedIn = true
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == nil)
        state.today = day1.next
        state.doneDays.insert(day1.next)
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == .notifications)
    }

    @Test func eachAskIsShownOnlyOnce() {
        var state = newcomer(doneOn: [day1, day1.next], today: day1.next)
        state.asked = [.signIn: day1]
        state.asked[.notifications] = day1.previous
        state.widgetSkippedInOnboarding = false
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == nil)
    }

    @Test func noNotificationAskOnceTheSystemPromptWasAnswered() {
        var state = newcomer(doneOn: [day1, day1.next], today: day1.next)
        state.asked = [.signIn: day1]
        state.notificationsUndecided = false
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == nil)
    }

    @Test func widgetAskOnlyIfSkippedInOnboardingAndStillMissing() {
        var state = newcomer(doneOn: [day1, day1.next, day1.advanced(by: 2)], today: day1.advanced(by: 2))
        state.asked = [.signIn: day1, .notifications: day1.next]
        state.widgetSkippedInOnboarding = false
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == nil)
        state.widgetSkippedInOnboarding = true
        state.hasWidget = true
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == nil)
        state.hasWidget = false
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == .widget)
    }

    @Test func noAskUnlessTodayIsDone() {
        var state = newcomer(doneOn: [day1], today: day1.next)
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == nil)
        state.doneDays.insert(day1.next)
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == .signIn)
    }

    @Test func futureDoneDaysDoNotCount() {
        var state = newcomer(doneOn: [day1, day1.next, day1.advanced(by: 2)], today: day1)
        state.asked = [.signIn: day1.previous]
        #expect(AskPolicy.ask(at: .doneFlowFinished, given: state) == nil)
    }

    @Test func openingFriendsSignedOutAlwaysNeedsSignIn() {
        var state = newcomer(doneOn: [], today: day1)
        state.asked = [.notifications: day1]
        #expect(AskPolicy.ask(at: .friendsOpened, given: state) == .signIn)
        state.isSignedIn = true
        #expect(AskPolicy.ask(at: .friendsOpened, given: state) == nil)
    }
}
