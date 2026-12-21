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

/// You: your face, your month, and the way to friends and settings.
struct YouView: View {
    @Environment(\.services) private var services
    @State private var path: [YouRoute] = []
    @State private var me: Person = FakeBackend.justin
    @State private var marks: [WhimDay: CalendarMark] = [:]
    @State private var hasRequests = false
    @State private var view: YouMode = .calendar
    @State private var entries: [YouList.Entry] = []
    @State private var firstEver: WhimDay?
    private let today = WhimDay(now: .now)
    /// Missed days start counting from your first done day.
    private var firstDay: WhimDay { firstEver ?? marks.keys.min() ?? today }

    /// This month first, then back to the month of your first whim.
    private var months: [WhimDay] {
        let first = firstDay.firstOfMonth
        var result: [WhimDay] = []
        var month = today.firstOfMonth
        while month >= first, result.count < 36 {
            result.append(month)
            month = month.addingMonths(-1)
        }
        return result.isEmpty ? [today.firstOfMonth] : result
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.large) {
                    HStack(spacing: Spacing.small) {
                        FriendFace(size: 48) { RefImage(ref: me.avatar) }
                        Text(me.name).whimsType(.title1)
                    }
                    GlassSegmented(selection: $view, segments: [
                        .init(value: .calendar, title: "Calendar", symbol: "calendar"),
                        .init(value: .list, title: "List", symbol: "list.bullet")
                    ])
                    Group {
                        switch view {
                        case .calendar:
                            // Months run back in time as you scroll, each fading in and out at the edges.
                            LazyVStack(alignment: .leading, spacing: Spacing.xxLarge) {
                                ForEach(Array(months.enumerated()), id: \.element) { index, month in
                                    ConstellationCalendar(
                                        month: month, showWeekdays: index == 0, today: today, marks: marks, firstDay: firstDay
                                    ) { path.append(.day($0)) }
                                        .scrollTransition(.interactive, axis: .vertical) { content, phase in
                                            content
                                                .opacity(phase.isIdentity ? 1 : 0.25)
                                                .offset(y: phase.value * 14)
                                        }
                                }
                            }
                        case .list:
                            YouList(entries: entries) { path.append(.day($0)) }
                        }
                    }
                    .transition(.opacity)
                }
                .padding(.bottom, Spacing.xxLarge)
                .padding(.horizontal, Spacing.medium)
                .foregroundStyle(Palette.ink)
            }
            .scrollEdgeEffectStyle(.soft, for: .top)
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

    private func load() async {
        me = await services.account.account().me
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
    /// Everything you've done, for the feelings bar and the list.
    func loadAllTime() async {
        let records = await services.days.records(from: today.advanced(by: -730), through: today)
        let sorted = records.sorted { $0.day > $1.day }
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
