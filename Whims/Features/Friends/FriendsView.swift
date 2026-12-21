import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// Requests, friends, and the two ways to add one: an invite link or your code.
struct FriendsView: View {
    @Binding var path: [YouRoute]
    @Environment(\.services) private var services
    @State private var friends: [Person] = []
    @State private var requests: [FriendRequest] = []
    @State private var invite: URL?
    @State private var showingCode = false
    @State private var justAdded: Person.ID?

    var body: some View {
        List {
            Section {
                HStack(spacing: Spacing.small) {
                    if let invite {
                        ShareLink(item: invite, message: Text("Do a small kind thing with me every day on Whims.")) {
                            AddTile(symbol: "paperplane.fill", title: "Send an invite", detail: "Text them a link")
                        }
                    }
                    Button { showingCode = true } label: {
                        AddTile(symbol: "qrcode", title: "Show your code", detail: "Scan it in person")
                    }
                }
                .buttonStyle(.plain)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            ForEach(requests) { request in
                Section {
                    VStack(alignment: .leading, spacing: Spacing.small) {
                        HStack(spacing: Spacing.small) {
                            FriendFace(size: 40) { RefImage(ref: request.from.avatar) }
                            Text("\(request.from.name) wants to be friends").whimsType(.bodyLarge)
                        }
                        HStack(spacing: Spacing.xSmall) {
                            Button { answer(request, accept: true) } label: {
                                Text("Accept").whimsType(.bodyMedium).frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.glassProminent)
                            .foregroundStyle(.white)
                            Button { answer(request, accept: false) } label: {
                                Text("Ignore").whimsType(.bodyMedium).frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.glass)
                        }
                    }
                    .padding(.vertical, Spacing.xxSmall)
                }
                .transition(.asymmetric(insertion: .opacity, removal: .opacity.combined(with: .scale(scale: 0.96))))
            }
            Section {
                if friends.isEmpty {
                    Text("No friends yet. Your first one is a text away.")
                        .whimsType(.bodyMedium)
                        .foregroundStyle(Palette.inkSecondary)
                }
                ForEach(friends) { person in
                    NavigationLink(value: YouRoute.friend(person)) {
                        HStack(spacing: Spacing.small) {
                            FriendFace(size: 40) { RefImage(ref: person.avatar) }
                            Text(person.name).whimsType(.bodyLarge)
                            if justAdded == person.id {
                                Text("New friend")
                                    .font(FeedType.meta())
                                    .foregroundStyle(Palette.ink.opacity(0.5))
                                    .transition(.blurFade)
                            }
                        }
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Ground())
        .foregroundStyle(Palette.ink)
        .navigationTitle("Friends")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showingCode) {
            YourCodeView(whim: services.schedule.dailyWhims(for: WhimDay(now: .now)).main)
        }
        .task { await load() }
        .sensoryFeedback(.success, trigger: friends.count)
    }

    private func load() async {
        friends = await (try? services.friends.friends()) ?? []
        requests = await (try? services.friends.requests()) ?? []
        invite = await services.account.inviteLink()
    }

    /// The request folds away; an accepted friend slides in at the top of your list.
    private func answer(_ request: FriendRequest, accept: Bool) {
        Task {
            try? await services.friends.answer(request.id, accept: accept)
            let newFriends = await (try? services.friends.friends()) ?? friends
            let newRequests = await (try? services.friends.requests()) ?? []
            withAnimation(.smooth(duration: 0.45)) {
                requests = newRequests
                friends = newFriends
            }
            if accept { justAdded = request.from.id }
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.smooth(duration: 0.6)) { justAdded = nil }
        }
    }
}

/// One of the two ways to add a friend: a soft tile, icon on top.
private struct AddTile: View {
    let symbol: String
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .frame(width: 40, height: 40)
                .background(Palette.ink.opacity(0.06), in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).whimsType(.bodyLarge).fontWeight(.medium)
                Text(detail).whimsType(.caption).foregroundStyle(Palette.ink.opacity(0.55))
            }
        }
        .foregroundStyle(Palette.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.medium)
        .background(.white, in: RoundedRectangle(cornerRadius: Radius.large, style: .continuous))
        .contentShape(Rectangle())
    }
}

/// A friend's days: a feed of what they did (default) or their month. Notes open only on days
/// you did the whim too, the same rule as Today.
struct FriendProfileView: View {
    private enum Mode: String, CaseIterable, Identifiable {
        case notes = "Notes", calendar = "Calendar"
        var id: Self { self }
    }

    let person: Person
    @Binding var path: [YouRoute]
    @Environment(\.services) private var services
    @State private var mode: Mode = .notes
    @State private var month = WhimDay(now: .now).firstOfMonth
    @State private var marks: [WhimDay: CalendarMark] = [:]
    @State private var recent: [FriendDay] = []
    @State private var myDays: Set<WhimDay> = []
    @State private var muted = false
    @State private var confirmingRemove = false
    private let today = WhimDay(now: .now)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.large) {
                HStack(spacing: Spacing.small) {
                    FriendFace(size: 56) { RefImage(ref: person.avatar) }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(person.name).whimsType(.title1)
                        Text("\(recent.count) whims in the last month")
                            .whimsType(.caption)
                            .foregroundStyle(Palette.ink.opacity(0.55))
                    }
                    if muted {
                        Image(systemName: "bell.slash").foregroundStyle(Palette.ink.opacity(0.5))
                            .accessibilityLabel("Muted")
                    }
                }
                Picker("Show", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                switch mode {
                case .notes: notes
                case .calendar: MonthCalendar(month: $month, today: today, marks: marks) { _ in }
                }
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.bottom, Spacing.xxLarge)
            .foregroundStyle(Palette.ink)
            .animation(.easeInOut(duration: 0.2), value: mode)
        }
        .background(Ground())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(muted ? "Unmute" : "Mute", systemImage: muted ? "bell" : "bell.slash") {
                        muted.toggle()
                        Task { try? await services.account.setMuted(person.id, muted: muted) }
                    }
                    Button("Remove friend", systemImage: "person.badge.minus", role: .destructive) {
                        confirmingRemove = true
                    }
                } label: {
                    Image(systemName: "person.crop.circle.badge.ellipsis")
                }
                .accessibilityLabel("Friend options")
            }
        }
        .confirmationDialog("Remove \(person.name)?", isPresented: $confirmingRemove, titleVisibility: .visible) {
            Button("Remove friend", role: .destructive) {
                Task {
                    try? await services.friends.remove(person.id)
                    path.removeLast()
                }
            }
        } message: {
            Text("You won't see each other's notes anymore. \(person.name) isn't told.")
        }
        .task {
            muted = await services.account.account().muted.contains(person.id)
            let start = today.advanced(by: -30)
            recent = await ((try? services.friends.days(of: person.id, from: start, through: today)) ?? [])
                .sorted { $0.done.at > $1.done.at }
            var mine: Set<WhimDay> = []
            for back in 0 ... 30 where await services.days.record(for: today.advanced(by: -back)) != nil {
                mine.insert(today.advanced(by: -back))
            }
            myDays = mine
        }
        .task(id: month) {
            let days = await (try? services.friends.days(of: person.id, from: month.firstOfMonth, through: month.lastOfMonth)) ?? []
            marks = Dictionary(days.map { friendDay in
                let kind = services.schedule.whim(id: friendDay.done.whimID)?.kind ?? .stranger
                return (friendDay.day, CalendarMark(photo: friendDay.note?.photo, kind: kind, feeling: friendDay.note?.feeling?.face))
            }, uniquingKeysWith: { first, _ in first })
        }
    }

    private var notes: some View {
        LazyVStack(alignment: .leading, spacing: 30) {
            if recent.isEmpty {
                Text("\(person.firstName) hasn't done a whim this month yet.")
                    .whimsType(.bodyMedium)
                    .foregroundStyle(Palette.ink.opacity(0.6))
            }
            ForEach(recent) { friendDay in
                let whim = services.schedule.whim(id: friendDay.done.whimID)
                VStack(alignment: .leading, spacing: 8) {
                    Text(friendDay.day.relativeLabel(from: today, includingToday: true))
                        .whimsType(.caption)
                        .foregroundStyle(Palette.ink.opacity(0.5))
                    if myDays.contains(friendDay.day), friendDay.note != nil {
                        FriendPost(friendDay: friendDay, whim: whim) {}
                    } else {
                        DidItRow(friendDay: friendDay, whim: whim)
                    }
                }
            }
        }
    }
}
