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

    var body: some View {
        List {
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
            }
            Section {
                if friends.isEmpty {
                    Text("No friends yet. Invite someone, or show them your code.")
                        .whimsType(.bodyMedium)
                        .foregroundStyle(Palette.inkSecondary)
                }
                ForEach(friends) { person in
                    NavigationLink(value: YouRoute.friend(person)) {
                        HStack(spacing: Spacing.small) {
                            FriendFace(size: 40) { RefImage(ref: person.avatar) }
                            Text(person.name).whimsType(.bodyLarge)
                        }
                    }
                }
            }
            Section {
                HStack(spacing: Spacing.xSmall) {
                    if let invite {
                        ShareLink(item: invite) {
                            Text("Invite").whimsType(.bodyMedium).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glass)
                    }
                    Button { showingCode = true } label: {
                        Text("My code").whimsType(.bodyMedium).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glass)
                }
                .controlSize(.large)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
        }
        .scrollContentBackground(.hidden)
        .background(Ground())
        .foregroundStyle(Palette.ink)
        .navigationTitle("Friends")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let invite {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: invite) { Image(systemName: "plus") }
                        .accessibilityLabel("Invite a friend")
                }
            }
        }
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

    private func answer(_ request: FriendRequest, accept: Bool) {
        Task {
            try? await services.friends.answer(request.id, accept: accept)
            withAnimation { Task { await load() } }
        }
    }
}

/// A friend's days. Their notes show only on days they shared with friends.
struct FriendProfileView: View {
    let person: Person
    @Binding var path: [YouRoute]
    @Environment(\.services) private var services
    @State private var month = WhimDay(now: .now).firstOfMonth
    @State private var marks: [WhimDay: CalendarMark] = [:]
    @State private var muted = false
    @State private var confirmingRemove = false
    private let today = WhimDay(now: .now)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xLarge) {
                HStack(spacing: Spacing.small) {
                    FriendFace(size: 48) { RefImage(ref: person.avatar) }
                    Text(person.name).whimsType(.title1)
                    if muted {
                        Image(systemName: "bell.slash").foregroundStyle(Palette.inkSecondary)
                            .accessibilityLabel("Muted")
                    }
                }
                MonthCalendar(month: $month, today: today, marks: marks) { _ in }
            }
            .padding(.horizontal, Spacing.medium)
            .foregroundStyle(Palette.ink)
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
                    Image(systemName: "ellipsis")
                }
                .accessibilityLabel("More")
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
        .task(id: month) {
            muted = await services.account.account().muted.contains(person.id)
            let days = await (try? services.friends.days(of: person.id, from: month.firstOfMonth, through: month.lastOfMonth)) ?? []
            marks = Dictionary(days.map { friendDay in
                let kind = services.schedule.whim(id: friendDay.done.whimID)?.kind ?? .stranger
                return (friendDay.day, CalendarMark(photo: friendDay.note?.photo, kind: kind, feeling: friendDay.note?.feeling?.face))
            }, uniquingKeysWith: { first, _ in first })
        }
    }
}
