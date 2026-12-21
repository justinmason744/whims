import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

enum YouRoute: Hashable {
    case day(WhimDay)
    case friends
    case friend(Person)
    case settings
}

/// You: your face and name up top, fixed, then your days as a calendar or a list. Both run oldest
/// to newest and open on today; they slide under the header with a soft fade.
struct YouView: View {
    @Environment(\.services) private var services
    @State private var path: [YouRoute] = []
    @State private var me: Person = FakeBackend.justin
    @State private var marks: [WhimDay: CalendarMark] = [:]
    @State private var hasRequests = false
    @State private var view: YouMode = .calendar
    @State private var entries: [YouList.Entry] = []
    @State private var firstEver: WhimDay?
    @State private var openDay: WhimDay?
    @State private var scrolledMonth: WhimDay?
    @State private var seenModes: Set<YouMode> = []
    @State private var nextUnlock: Date?
    private let today = WhimDay(now: .now)
    /// Missed days start counting from your first done day.
    private var firstDay: WhimDay { firstEver ?? marks.keys.min() ?? today }

    /// From the month of your first whim through three months ahead.
    private var months: [WhimDay] {
        var result: [WhimDay] = []
        var month = max(firstDay.firstOfMonth, today.firstOfMonth.addingMonths(-35))
        let last = today.firstOfMonth.addingMonths(3)
        while month <= last {
            result.append(month)
            month = month.addingMonths(1)
        }
        return result
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                VStack(spacing: Spacing.large) {
                    ProfileHeader(me: $me)
                    Picker("Show", selection: $view) {
                        Text("Calendar").tag(YouMode.calendar)
                        Text("List").tag(YouMode.list)
                    }
                    .pickerStyle(.segmented)
                    .controlSize(.large)
                }
                .padding(.horizontal, Spacing.xLarge)
                .padding(.bottom, Spacing.small)
                ZStack {
                    switch view {
                    case .calendar: calendar.transition(.opacity)
                    case .list:
                        YouList(entries: entries, nextUnlock: nextUnlock) { openDay = $0 }
                            .transition(.opacity)
                    }
                }
                // The crossfade plays the first time you open each view, then switching is instant.
                .animation(seenModes.contains(view) ? nil : .smooth(duration: 0.3), value: view)
                .onChange(of: view) { old, _ in seenModes.insert(old) }
                // Run under the tab bar so the last rows aren't cut off by the safe area.
                .ignoresSafeArea(.container, edges: .bottom)
                .mask(alignment: .top) {
                    // Days fade out as they slide up under the header.
                    VStack(spacing: 0) {
                        LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: 28)
                        Color.black
                    }
                }
            }
            .foregroundStyle(Palette.ink)
            .background(Ground())
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { path.append(.friends) } label: {
                        Image(systemName: "person.2")
                            .overlay(alignment: .topTrailing) {
                                if hasRequests {
                                    Circle().fill(.red).frame(width: 8, height: 8).offset(x: 4, y: -3)
                                }
                            }
                    }
                    .accessibilityLabel(hasRequests ? "Friends, new request" : "Friends")
                    Button("Settings", systemImage: "gearshape") { path.append(.settings) }
                }
            }
            .navigationDestination(for: YouRoute.self) { route in
                switch route {
                case let .day(day): DayView(day: day)
                case .friends: FriendsView(path: $path)
                case let .friend(person): FriendProfileView(person: person, path: $path)
                case .settings: SettingsView()
                }
            }
        }
        .sheet(item: $openDay) { day in DaySheet(day: day) }
        .task {
            await load()
            await loadAllTime()
        }
        .sensoryFeedback(.selection, trigger: view)
        .onChange(of: path) { _, new in
            if new.isEmpty { Task {
                await load()
                await loadAllTime()
            } }
        }
    }

    private var calendar: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Array(months.enumerated()), id: \.element) { index, month in
                    MonthGrid(month: month, showWeekdays: index == 0, today: today, marks: marks, firstDay: firstDay) {
                        openDay = $0
                    }
                    // Room above each month's name so the opening one clears the header's fade.
                    .padding(.top, 36)
                    .id(month)
                }
            }
            .scrollTargetLayout()
            .padding(.horizontal, Spacing.xLarge)
            .padding(.bottom, 140)
        }
        .scrollPosition(id: $scrolledMonth, anchor: .top)
        // Opens on this month the first time; after that it stays where you left it.
        .onAppear { if scrolledMonth == nil { scrolledMonth = today.firstOfMonth } }
    }

    private func load() async {
        let account = await services.account.account()
        me = account.me
        let start = Calendar.current.startOfDay(for: .now)
        nextUnlock = Calendar.current.date(byAdding: .minute, value: 24 * 60 + account.notifications.dailyWhimMinute, to: start)
        hasRequests = await !((try? services.friends.requests()) ?? []).isEmpty
        let records = await services.days.records(from: today.advanced(by: -1100), through: today)
        marks = Dictionary(uniqueKeysWithValues: records.map { record in
            let kind = services.schedule.whim(id: record.done.whimID)?.kind ?? .stranger
            return (record.day, CalendarMark(photo: record.note?.photo, kind: kind, feeling: record.note?.feeling?.face))
        })
    }
}

enum YouMode: Hashable { case calendar, list }

extension YouView {
    /// Everything you've done, oldest first, for the list.
    func loadAllTime() async {
        let records = await services.days.records(from: today.advanced(by: -730), through: today)
        let sorted = records.sorted { $0.day < $1.day }
        entries = sorted.compactMap { record in
            services.schedule.whim(id: record.done.whimID).map { YouList.Entry(record: record, whim: $0) }
        }
        firstEver = records.map(\.day).min()
    }
}

/// One past day: the whim, your note, and friends' notes from that day.
struct DayView: View {
    let day: WhimDay
    @Environment(\.services) private var services
    @State private var record: DayRecord?
    @State private var friendDays: [FriendDay] = []
    @State private var me: Person = FakeBackend.justin

    var body: some View {
        let whim = record.flatMap { services.schedule.whim(id: $0.done.whimID) } ?? services.schedule.dailyWhims(for: day).main
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xLarge) {
                HStack(spacing: Spacing.small) {
                    CharacterView(kind: whim.kind, mood: .done)
                        .frame(width: 48, height: 48)
                    Text(whim.text).whimsType(.title2)
                }
                if let record {
                    VStack(alignment: .leading, spacing: Spacing.small) {
                        PostHeader(person: me, line: "You \(whim.done)", time: record.done.at.shortTime)
                        if let note = record.note {
                            NoteBody(note: note, kind: whim.kind)
                        }
                    }
                }
                ForEach(friendDays) { friendDay in
                    let friendWhim = services.schedule.whim(id: friendDay.done.whimID)
                    if friendDay.note != nil {
                        FriendPost(friendDay: friendDay, whim: friendWhim) {}
                    } else {
                        DidItRow(friendDay: friendDay, whim: friendWhim)
                    }
                }
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.bottom, Spacing.xxLarge)
            .foregroundStyle(Palette.ink)
        }
        .scrollEdgeEffectStyle(.soft, for: .top)
        .background(Ground())
        .navigationTitle(day.longTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            me = await services.account.account().me
            record = await services.days.record(for: day)
            // Friends' notes for a past day open only if you were done that day.
            friendDays = await record == nil ? [] : ((try? services.friends.friendDays(on: day)) ?? [])
        }
    }
}
