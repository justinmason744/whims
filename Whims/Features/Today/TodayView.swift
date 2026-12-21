import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

struct TodayView: View {
    @Bindable var model: TodayModel
    @Environment(\.services) private var services
    /// The day whose whim is pinned in the bar while you scroll the feed; nil while the top is in view.
    @State private var pinned: PinnedWhim?

    var body: some View {
        NavigationStack {
            ZStack {
                Ground(holdGlow: model.holdProgress)
                if let today = model.today {
                    if today.isDone {
                        TodayDoneView(model: model, today: today, pinned: $pinned)
                            .transition(.opacity)
                    } else {
                        TodayOpenView(model: model, today: today)
                            .transition(.opacity)
                    }
                }
                if model.blooming {
                    Bloom()
                }
            }
            .animation(.easeInOut(duration: 0.6), value: model.isDone)
            .toolbar {
                // The date, centered in the bar. The whim you've scrolled into floats just under it.
                ToolbarItem(placement: .principal) {
                    Text(model.today?.day.longTitle ?? "")
                        .font(FeedType.whim)
                        .foregroundStyle(Palette.ink)
                        .frame(width: 220)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Your code", systemImage: "qrcode") { model.sheet = .code }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await model.load(services)
            await model.welcomeNewcomer()
        }
        // The composer is full screen and brings its own watercolor in, so the system slide is off.
        .fullScreenCover(isPresented: Binding(get: { model.composing }, set: { model.composing = $0 })) {
            NoteSheet(model: model) { Task { await model.composerClosed() } }
                .presentationBackground(.clear)
        }
        .sheet(item: $model.sheet, onDismiss: {
            Task { await model.doneFlowFinished() }
        }, content: { sheet in
            switch sheet {
            case .signIn:
                SignInSheet(model: model)
            case .code:
                YourCodeView(whim: model.whim, me: model.me)
            case .invite:
                InviteSheet(whim: model.whim)
            }
        })
    }
}

// MARK: Not done

private struct TodayOpenView: View {
    @Bindable var model: TodayModel
    let today: Today
    /// 0 today's whim, 1 the other one, 2 tomorrow (locked).
    @State private var page: Int? = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var wind: CGFloat = 0
    private var current: Int { page ?? 0 }
    private var isLocked: Bool { current == 2 }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            ZStack(alignment: .top) {
                OrbitFaces(people: model.friendDays.map(\.person), wind: wind, hold: model.holdProgress)
                    .frame(height: 220)
                    .opacity(isLocked ? 0 : 1)
                    .animation(.smooth(duration: 0.4), value: isLocked)
                // Native paging: the swipe follows your finger and settles on a page.
                ScrollView(.horizontal) {
                    HStack(spacing: 0) {
                        WhimPage(
                            whim: today.daily.main,
                            isCurrent: current == 0,
                            mood: mood,
                            hold: model.holdProgress,
                            blooming: model.blooming
                        )
                        .id(0)
                        WhimPage(
                            whim: today.daily.other,
                            isCurrent: current == 1,
                            mood: mood,
                            hold: model.holdProgress,
                            blooming: model.blooming
                        )
                        .id(1)
                        LockedPage(isCurrent: current == 2, unlock: model.nextUnlock)
                            .id(2)
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollIndicators(.hidden)
                .scrollPosition(id: $page)
                // How far the swipe is between pages, -0.5...0.5: the friends feel it go past.
                .onScrollGeometryChange(for: CGFloat.self) { geometry in
                    let width = max(1, geometry.containerSize.width)
                    let pages = geometry.contentOffset.x / width
                    return pages - pages.rounded()
                } action: { _, new in
                    wind = new
                }
                .padding(.top, 40)
                PageDots(count: 3, selected: current)
                    .padding(.top, 40 + 160 + 28 + 100 + 18)
            }
            .frame(height: 420)
            Spacer(minLength: 0)
            VStack(spacing: Spacing.medium) {
                Text(caption)
                    .whimsType(.caption)
                    .foregroundStyle(Palette.ink.opacity(isLocked ? 0.5 : 1))
                    .contentTransition(.opacity)
                    .frame(height: 18)
                HoldToConfirm(progress: $model.holdProgress) {
                    Task { await model.holdFinished() }
                }
                .disabled(isLocked)
                .opacity(isLocked ? 0 : 1)
                .blur(radius: isLocked ? 6 : 0)
            }
            .padding(.horizontal, Spacing.xLarge)
            .padding(.bottom, Spacing.xxLarge)
            .animation(.smooth(duration: 0.3), value: isLocked)
        }
        .onChange(of: page) { _, newPage in
            // Paging between the two whims picks the one you'll do.
            guard let newPage, newPage < 2 else { return }
            let showingMain = today.whim.id == today.daily.main.id
            if (newPage == 0) != showingMain { model.switchWhim() }
        }
        .sensoryFeedback(.selection, trigger: page)
        .accessibilityAction(named: "Show the other whim") { page = current == 0 ? 1 : 0 }
    }

    private var mood: CharacterView.Mood { model.holdProgress > 0 ? .holding : .waiting }

    private var caption: String {
        if isLocked { return "Opens \(model.nextUnlock.formatted(.dateTime.weekday(.wide).hour().minute()))" }
        return model.friendDays.isEmpty ? "" : "\(model.doneNames) did it today"
    }
}

// MARK: Done: the week's feed

/// The whim pinned in the bar while scrolling, so you always know what people were doing.
struct PinnedWhim: Hashable, Identifiable {
    let label: String
    let whim: Whim
    var id: String { label + whim.id.rawValue }
}

private struct SectionTop: Equatable {
    let day: WhimDay
    let minY: CGFloat
}

private struct TodayDoneView: View {
    @Bindable var model: TodayModel
    let today: Today
    @Binding var pinned: PinnedWhim?
    @State private var tops: [WhimDay: CGFloat] = [:]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                // Yours first, on a lighter tone that fades out where your friends' notes begin.
                VStack(alignment: .leading, spacing: Spacing.large) {
                    DayHeader(label: nil, whim: today.whim, done: true)
                        .reportTop(today.day, into: $tops)
                    MyDayPost(model: model, today: today)
                }
                .padding(.top, Spacing.xSmall)
                .padding(.bottom, Spacing.xxLarge)
                .background(alignment: .bottom) { MySectionTone() }
                VStack(alignment: .leading, spacing: Spacing.xLarge) {
                    ForEach(model.visibleFriendDays) { friendDay in
                        if friendDay.note?.hasContent == true {
                            FriendPost(friendDay: friendDay, whim: model.whim(for: friendDay)) {
                                Task { await model.toggleNice(friendDay) }
                            }
                        } else {
                            DidItRow(friendDay: friendDay, whim: model.whim(for: friendDay))
                        }
                    }
                }
                .padding(.top, Spacing.large)

                ForEach(model.pastDays) { feedDay in
                    PastDaySection(model: model, feedDay: feedDay)
                        .reportTop(feedDay.day, into: $tops)
                        .padding(.top, 48)
                }

                CaughtUp(hasFriends: !model.friendDays.isEmpty, tomorrow: model.tomorrowTime)
                    .padding(.top, 56)
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.bottom, 80)
        }
        .coordinateSpace(name: "feed")
        .scrollEdgeEffectStyle(.soft, for: .top)
        .overlay(alignment: .top) {
            ZStack {
                if let pinned {
                    PinnedWhimTitle(pinned: pinned)
                        .id(pinned.id)
                        .transition(.blurFade)
                }
            }
            .animation(.smooth(duration: 0.45), value: pinned)
            .allowsHitTesting(false)
        }
        .overlay(alignment: .top) {
            // A wash of the ground under the bar, so posts fade out before they reach the pinned whim.
            GeometryReader { proxy in
                LinearGradient(stops: [
                    .init(color: Color(white: 0.975), location: 0),
                    .init(color: Color(white: 0.975), location: 0.78),
                    .init(color: Color(white: 0.975).opacity(0), location: 1)
                ], startPoint: .top, endPoint: .bottom)
                    .frame(height: proxy.safeAreaInsets.top + 24)
                    .offset(y: -proxy.safeAreaInsets.top)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .onChange(of: tops) { updatePinned() }
        .onDisappear { pinned = nil }
    }

    /// Pins the last day whose header has scrolled under the bar, once today's header is out of view.
    private func updatePinned() {
        let passed = tops.filter { $0.value < 40 }.keys.sorted(by: >)
        guard let day = passed.last, (tops[today.day] ?? 0) < -40 else {
            pinned = nil
            return
        }
        if day == today.day {
            pinned = PinnedWhim(label: "Today", whim: today.whim)
        } else if let feedDay = model.pastDays.first(where: { $0.day == day }) {
            pinned = PinnedWhim(label: feedDay.day.relativeLabel(from: today.day), whim: feedDay.whim)
        }
    }
}

/// A soft lift behind your own post: whiter at the top, gone by the time the feed starts.
private struct MySectionTone: View {
    var body: some View {
        LinearGradient(
            stops: [
                .init(color: .white.opacity(0.75), location: 0),
                .init(color: .white.opacity(0.55), location: 0.7),
                .init(color: .white.opacity(0), location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .padding(.horizontal, -Spacing.medium)
        .padding(.top, -400)
        .allowsHitTesting(false)
    }
}

private extension View {
    func reportTop(_ day: WhimDay, into tops: Binding<[WhimDay: CGFloat]>) -> some View {
        onGeometryChange(for: CGFloat.self) { $0.frame(in: .named("feed")).minY } action: { minY in
            tops.wrappedValue[day] = (minY / 8).rounded() * 8
        }
    }
}

extension WhimDay {
    /// "Yesterday", the weekday within the week, or the date further back.
    func relativeLabel(from today: WhimDay, includingToday: Bool = false) -> String {
        if includingToday, self == today { return "Today" }
        if self == today.advanced(by: -1) { return "Yesterday" }
        if self >= today.advanced(by: -6) { return date.formatted(.dateTime.weekday(.wide)) }
        return date.formatted(.dateTime.month(.wide).day())
    }
}

/// A day's whim at the top of its part of the feed.
private struct DayHeader: View {
    let label: String?
    let whim: Whim
    let done: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let label {
                Text(label)
                    .font(FeedType.meta(.medium))
                    .foregroundStyle(Palette.ink.opacity(0.5))
            }
            HStack(alignment: .center, spacing: Spacing.small) {
                CharacterView(kind: whim.kind, mood: done ? .done : .waiting, grey: !done)
                    .frame(width: 64, height: 64)
                Text(whim.text)
                    .font(FeedType.whim)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

private struct PastDaySection: View {
    @Bindable var model: TodayModel
    let feedDay: FeedDay

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            DayHeader(
                label: feedDay.day.relativeLabel(from: model.today?.day ?? feedDay.day),
                whim: feedDay.whim,
                done: feedDay.mine != nil
            )
            if let mine = feedDay.mine {
                VStack(alignment: .leading, spacing: Spacing.small) {
                    PostHeader(person: model.me, line: "You", time: mine.done.at.relative())
                    if let note = mine.note { NoteBody(note: note, kind: feedDay.whim.kind) }
                }
            }
            ForEach(feedDay.friends) { friendDay in
                if feedDay.notesOpen, friendDay.note?.hasContent == true {
                    FriendPost(friendDay: friendDay, whim: model.whim(for: friendDay)) {
                        Task { await model.toggleNice(friendDay) }
                    }
                } else {
                    DidItRow(friendDay: friendDay, whim: model.whim(for: friendDay))
                }
            }
            if !feedDay.notesOpen, !feedDay.friends.isEmpty {
                Label("Notes open on days you did the whim too.", systemImage: "lock")
                    .whimsType(.caption)
                    .foregroundStyle(Palette.ink.opacity(0.55))
            }
        }
    }
}

private struct MyDayPost: View {
    @Bindable var model: TodayModel
    let today: Today

    var body: some View {
        if let done = today.done {
            VStack(alignment: .leading, spacing: Spacing.small) {
                PostHeader(person: model.me, line: "You", time: done.at.shortTime) {
                    Menu {
                        Button(today.note == nil ? "Add a note" : "Edit note", systemImage: "pencil") { model.openComposer() }
                        if let note = today.note {
                            if note.audience == .friends {
                                Button("Make it only mine", systemImage: "lock") { Task { await model.setAudience(.onlyMe) } }
                            } else {
                                Button("Share with friends", systemImage: "person.2") { Task { await model.setAudience(.friends) } }
                            }
                            Button("Delete note", systemImage: "trash", role: .destructive) {
                                Task { await model.deleteNote() }
                            }
                        }
                        if model.canUndo() {
                            Button("I didn't do it", systemImage: "arrow.uturn.backward") {
                                Task { await model.undoDone() }
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Palette.ink.opacity(0.4))
                            .frame(width: 36, height: 36)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Note options")
                }
                if let note = today.note {
                    NoteBody(note: note, kind: today.whim.kind)
                    if note.audience == .onlyMe {
                        Label("Only you can see this note", systemImage: "lock")
                            .whimsType(.caption)
                            .foregroundStyle(Palette.ink.opacity(0.55))
                    }
                } else {
                    Button {
                        model.openComposer()
                    } label: {
                        Label("Add a note", systemImage: "plus")
                            .whimsType(.bodyLarge)
                            .frame(maxWidth: .infinity)
                            .frame(height: 30)
                    }
                    .buttonStyle(.glass)
                    .controlSize(.large)
                    .foregroundStyle(Palette.ink)
                }
            }
        }
    }
}

/// The end of the week's feed: a small celebration, with every character coming to life.
private struct CaughtUp: View {
    let hasFriends: Bool
    let tomorrow: String
    @Environment(\.services) private var services
    @State private var invite: URL?
    @State private var shown = false

    var body: some View {
        VStack(spacing: Spacing.medium) {
            HStack(spacing: -6) {
                ForEach(Array(Kind.allCases.enumerated()), id: \.offset) { index, kind in
                    CharacterView(kind: kind, mood: .done, reveal: shown, revealDelay: Double(index) * 0.18)
                        .frame(width: 72, height: 72)
                        .offset(y: index % 2 == 0 ? 0 : -10)
                        .opacity(shown ? 1 : 0)
                }
            }
            if hasFriends {
                Text("You're all caught up.")
                    .whimsType(.title2)
                Text("Tomorrow's whim comes at \(tomorrow).")
                    .whimsType(.bodyMedium)
                    .foregroundStyle(Palette.ink.opacity(0.6))
            } else {
                Text("Whims is better with friends.")
                    .whimsType(.title2)
            }
            if let invite {
                ShareLink(item: invite) {
                    Text("Invite a friend").whimsType(.bodyLarge).padding(.horizontal, Spacing.small)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
                .foregroundStyle(Palette.ink)
                .padding(.top, 4)
            }
        }
        .foregroundStyle(Palette.ink)
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .onAppear { shown = true }
        .sensoryFeedback(.success, trigger: shown)
        .task { invite = await services.account.inviteLink() }
    }
}
