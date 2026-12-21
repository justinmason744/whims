import Foundation
import Observation
import SwiftUI
import UserNotifications
import WhimsCore
import WhimsData

/// Today: the whim, the hold, your note and friends' notes.
@MainActor
@Observable
final class TodayModel {
    enum Sheet: Identifiable {
        case signIn
        case code
        case invite

        var id: Self { self }
    }

    private(set) var today: Today?
    private(set) var friendDays: [FriendDay] = []
    /// The six days before today, newest first, for the feed under today.
    private(set) var pastDays: [FeedDay] = []
    private(set) var me: Person = FakeBackend.justin
    private(set) var defaultAudience: Audience?
    private(set) var dailyWhimMinute = 8 * 60
    var sheet: Sheet?
    /// 0...1 while "I did it" is held.
    var holdProgress = 0.0
    /// The paint bloom right after the hold finishes.
    var blooming = false
    /// The note composer is open, full screen over today.
    var composing = false

    private var services: Services?
    private var askedOn: [Ask: WhimDay] = [:]
    /// Fresh from onboarding in this launch.
    var isNewcomer = false
    private var welcomed = false

    func load(_ services: Services, day: WhimDay = WhimDay(now: .now)) async {
        self.services = services
        let daily = services.schedule.dailyWhims(for: day)
        let record = await services.days.record(for: day)
        today = (try? Today(daily, done: record?.done, note: record?.note)) ?? Today(daily)
        let account = await services.account.account()
        me = account.me
        defaultAudience = account.defaultAudience
        dailyWhimMinute = account.notifications.dailyWhimMinute
        friendDays = await (try? services.friends.friendDays(on: day)) ?? []
        var past: [FeedDay] = []
        for back in 1 ... 6 {
            let earlier = day.advanced(by: -back)
            let friends = await (try? services.friends.friendDays(on: earlier)) ?? []
            await past.append(FeedDay(
                day: earlier,
                whim: services.schedule.dailyWhims(for: earlier).main,
                mine: services.days.record(for: earlier),
                friends: friends.sorted { $0.done.at > $1.done.at }
            ))
        }
        pastDays = past
    }

    func whimByID(_ id: Whim.ID) -> Whim? {
        services?.schedule.whim(id: id)
    }

    /// The whim a friend did (the day's main whim or its other one).
    func whim(for friendDay: FriendDay) -> Whim? {
        services?.schedule.whim(id: friendDay.done.whimID)
    }

    // MARK: Derived

    var whim: Whim? { today?.whim }

    /// When tomorrow's whim opens: tomorrow at the daily whim time.
    var nextUnlock: Date {
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: .now)) ?? .now
        return calendar.date(byAdding: .minute, value: dailyWhimMinute, to: tomorrow) ?? tomorrow
    }

    var isDone: Bool { today?.isDone ?? false }

    /// Friends who are done today: shown as faces before you're done, as notes after.
    var doneNames: String { namesList(friendDays.map(\.person.firstName)) }

    /// Friends' notes you may read now (ADR 0002): only once you're done, only audience Friends.
    var visibleFriendDays: [FriendDay] {
        guard let today else { return [] }
        return friendDays.filter { friendDay in
            guard let note = friendDay.note else { return today.friendsUnlocked }
            return FriendNoteVisibility(noteDay: note.day, audience: note.audience, viewer: today) == .visible
        }
    }

    var tomorrowTime: String {
        let date = Calendar.current.date(bySettingHour: dailyWhimMinute / 60, minute: dailyWhimMinute % 60, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }

    func canUndo(at now: Date = .now) -> Bool { today?.canUndo(at: now) ?? false }

    // MARK: Actions

    func switchWhim() {
        try? today?.switchWhim()
    }

    /// The hold finished: bloom, mark done, then open the note sheet.
    func holdFinished() async {
        guard var state = today, let services else { return }
        blooming = true
        do {
            try state.markDone(at: .now)
        } catch { return }
        if let done = state.done { try? await services.days.markDone(done) }
        try? await Task.sleep(for: .milliseconds(1000))
        today = state
        holdProgress = 0
        // The composer's watercolor picks up where the bloom is, then the bloom goes.
        openComposer()
        try? await Task.sleep(for: .milliseconds(700))
        blooming = false
    }

    /// The composer closed: then, and only then, any one-time ask.
    func composerClosed() async {
        setComposing(false)
        await doneFlowFinished()
    }

    func openComposer() { setComposing(true) }

    /// Shown and hidden without the system's slide: the composer animates its own watercolor.
    private func setComposing(_ isOn: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { composing = isOn }
    }

    func undoDone() async {
        guard var state = today, let services else { return }
        try? state.undoDone(at: .now)
        try? await services.days.undoDone(on: state.day)
        today = state
    }

    /// Saves after the audience is known. `audience` is set when this note answered the one-time question.
    func save(_ draft: NoteDraft, choosing audience: Audience?) async {
        guard var state = today, let services else { return }
        if let audience, defaultAudience == nil {
            try? await services.account.setDefaultAudience(audience)
            defaultAudience = audience
        }
        let id = state.note?.id ?? Note.ID()
        guard let note = try? draft.makeNote(id: id, day: state.day, defaultAudience: defaultAudience) else { return }
        try? await services.days.save(note)
        try? state.setNote(note)
        today = state
    }

    /// Changes who sees today's note only; the default stays as it is.
    func setAudience(_ audience: Audience) async {
        guard let note = today?.note else { return }
        var draft = NoteDraft(editing: note)
        draft.audienceOverride = audience
        await save(draft, choosing: nil)
    }

    func deleteNote() async {
        guard var state = today, let services else { return }
        try? await services.days.deleteNote(on: state.day)
        try? state.setNote(nil)
        today = state
    }

    func toggleNice(_ friendDay: FriendDay) async {
        guard let services else { return }
        if let pastIndex = pastDays.firstIndex(where: { $0.friends.contains { $0.id == friendDay.id } }),
           let index = pastDays[pastIndex].friends.firstIndex(where: { $0.id == friendDay.id }) {
            pastDays[pastIndex].friends[index].isNicedByMe.toggle()
            try? await services.friends.nice(friendDay.id, on: pastDays[pastIndex].friends[index].isNicedByMe)
            return
        }
        guard let index = friendDays.firstIndex(where: { $0.id == friendDay.id }) else { return }
        friendDays[index].isNicedByMe.toggle()
        try? await services.friends.nice(friendDay.id, on: friendDays[index].isNicedByMe)
    }

    /// The note sheet closed after done: maybe one gentle ask (never more than one a day).
    func doneFlowFinished() async {
        guard let services, let state = today else { return }
        let account = await services.account.account()
        let doneDays = await Set(services.days.records(from: state.day.advanced(by: -365), through: state.day).map(\.day))
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        let askState = await AskState(
            today: state.day,
            doneDays: doneDays,
            isSignedIn: account.isSignedIn,
            notificationsUndecided: settings.authorizationStatus == .notDetermined,
            widgetSkippedInOnboarding: false,
            hasWidget: false,
            asked: askedOn
        )
        guard let ask = AskPolicy.ask(at: .doneFlowFinished, given: askState) else { return }
        askedOn[ask] = state.day
        try? await Task.sleep(for: .milliseconds(500))
        switch ask {
        case .signIn:
            sheet = .signIn
        case .notifications:
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        case .widget:
            break
        }
    }

    /// Someone fresh from onboarding lands here before their first "I did it": a short note that
    /// whims are better with friends, once.
    func welcomeNewcomer() async {
        guard isNewcomer, !welcomed, today?.isDone == false else { return }
        welcomed = true
        try? await Task.sleep(for: .seconds(1.6))
        guard sheet == nil else { return }
        sheet = .invite
    }

    func signIn(with provider: SignInProvider) async {
        try? await services?.account.signIn(with: provider)
    }
}

/// One earlier day in the feed: its whim, your record and friends who did it.
struct FeedDay: Identifiable {
    let day: WhimDay
    let whim: Whim
    let mine: DayRecord?
    var friends: [FriendDay]

    var id: WhimDay { day }
    /// You read friends' notes only from days you did the whim too (ADR 0002, extended to the week).
    var notesOpen: Bool { mine != nil }
}
