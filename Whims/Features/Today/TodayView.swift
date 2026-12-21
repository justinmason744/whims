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
                if let pinned {
                    ToolbarItem(placement: .principal) {
                        PinnedWhimPill(pinned: pinned)
                            .id(pinned.id)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Your code", systemImage: "qrcode") { model.sheet = .code }
                }
            }
            .navigationTitle(pinned == nil ? (model.today?.day.longTitle ?? "") : "")
            .navigationBarTitleDisplayMode(.inline)
            .animation(.spring(duration: 0.45, bounce: 0.2), value: pinned)
        }
        .task {
            await model.load(services)
            await model.welcomeNewcomer()
        }
        .sheet(item: $model.sheet, onDismiss: {
            Task { await model.doneFlowFinished() }
        }, content: { sheet in
            switch sheet {
            case .note:
                NoteSheet(model: model)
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
    @State private var dragOffset: CGFloat = 0
    /// +1 when the next whim comes in from the right, -1 from the left.
    @State private var direction: CGFloat = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            ZStack(alignment: .top) {
                OrbitFaces(people: model.friendDays.map(\.person))
                    .frame(height: 220)
                VStack(spacing: 28) {
                    CharacterView(kind: today.whim.kind, mood: model.holdProgress > 0 ? .holding : .waiting, reveal: true)
                        .id(today.whim.id)
                        .frame(width: 190, height: 160)
                        .scaleEffect(model.blooming && !reduceMotion ? 1.18 : 1)
                        .animation(Motion.holdSpring.standard, value: model.blooming)
                        .transition(.opacity)
                    Text(today.whim.text)
                        .whimsType(.whim)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 300, minHeight: 66, alignment: .top)
                        .id(today.whim.id)
                        .transition(.asymmetric(
                            insertion: .offset(x: reduceMotion ? 0 : 48 * direction).combined(with: .opacity),
                            removal: .offset(x: reduceMotion ? 0 : -48 * direction).combined(with: .opacity)
                        ))
                    PageDots(count: 2, selected: today.whim.id == today.daily.main.id ? 0 : 1)
                }
                .padding(.top, 40)
                .offset(x: dragOffset * 0.2)
            }
            .frame(height: 420)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 20)
                    .onChanged { dragOffset = $0.translation.width }
                    .onEnded { value in
                        if abs(value.translation.width) > 60 {
                            direction = value.translation.width < 0 ? 1 : -1
                            withAnimation(.easeInOut(duration: 0.45)) { model.switchWhim() }
                        }
                        withAnimation(.spring(duration: 0.4)) { dragOffset = 0 }
                    }
            )
            .accessibilityAction(named: "Show the other whim") { model.switchWhim() }
            Spacer(minLength: 0)
            VStack(spacing: Spacing.medium) {
                if !model.friendDays.isEmpty {
                    Text("\(model.doneNames) did it today")
                        .whimsType(.caption)
                        .foregroundStyle(Palette.ink)
                }
                HoldToConfirm(progress: $model.holdProgress) {
                    Task { await model.holdFinished() }
                }
            }
            .padding(.bottom, Spacing.xxLarge)
        }
        .padding(.horizontal, Spacing.xLarge)
        .sensoryFeedback(.selection, trigger: today.whim.id)
    }
}

private struct PageDots: View {
    let count: Int
    let selected: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0 ..< count, id: \.self) { index in
                Circle()
                    .fill(Palette.ink.opacity(index == selected ? 0.85 : 0.2))
                    .frame(width: 6, height: 6)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: selected)
        .accessibilityHidden(true)
    }
}

/// Friends who are done today drift around the character, above the whim. Never over text.
private struct OrbitFaces: View {
    let people: [Person]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Centers relative to the top-center of a 220-tall band that holds only the character.
    private let slots: [(CGFloat, CGFloat, CGFloat)] = [
        (-138, 58, 50), (134, 40, 46), (150, 150, 40), (-152, 160, 42), (0, -6, 0)
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            ZStack(alignment: .top) {
                Color.clear
                ForEach(Array(people.prefix(4).enumerated()), id: \.element.id) { index, person in
                    let (x, y, size) = slots[index]
                    let drift = reduceMotion ? 0 : CGFloat(sin(time / 3 + Double(index) * 1.7)) * 5
                    FriendFace(size: size) { RefImage(ref: person.avatar) }
                        .offset(x: x + drift, y: y + CGFloat(cos(time / 3.4 + Double(index))) * (reduceMotion ? 0 : 4))
                        .accessibilityLabel("\(person.name) did it")
                }
            }
        }
    }
}

/// The paint bloom after the hold: from the pebble to the whole screen, then settles.
private struct Bloom: View {
    @State private var grown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let ramp = Palette.hold
        GeometryReader { proxy in
            Circle()
                .fill(RadialGradient(
                    colors: [ramp.soft, ramp.mid.opacity(0.7), ramp.wash],
                    center: .center,
                    startRadius: 0,
                    endRadius: 500
                ))
                .frame(width: 120, height: 120)
                .scaleEffect(grown ? (reduceMotion ? 1 : 16) : 0.4)
                .opacity(grown ? 0.9 : 0)
                .position(x: proxy.size.width / 2, y: proxy.size.height - 120)
                .blur(radius: 20)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear {
            withAnimation(Motion.holdBloom.animation(reduceMotion: reduceMotion)) { grown = true }
        }
        .transition(.opacity.animation(.easeOut(duration: 0.5)))
    }
}

// MARK: Done: the week's feed

/// The whim pinned in the bar while scrolling, so you always know what people were doing.
struct PinnedWhim: Hashable, Identifiable {
    let label: String
    let whim: Whim
    var id: String { label + whim.id.rawValue }
}

private struct PinnedWhimPill: View {
    let pinned: PinnedWhim

    var body: some View {
        HStack(spacing: 6) {
            CharacterView(kind: pinned.whim.kind, mood: .done, boils: false)
                .frame(width: 30, height: 30)
            VStack(alignment: .leading, spacing: 0) {
                Text(pinned.label)
                    .font(Allo.font(.medium, size: 11, relativeTo: .caption2))
                    .foregroundStyle(Palette.ink.opacity(0.55))
                Text(pinned.whim.text)
                    .font(Allo.font(.medium, size: 14, relativeTo: .footnote))
                    .tracking(-0.2)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
            }
        }
        .padding(.trailing, 6)
        .frame(maxWidth: 250, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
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
                DayHeader(label: nil, whim: today.whim, done: true)
                    .padding(.top, Spacing.xSmall)
                    .reportTop(today.day, into: $tops)
                VStack(alignment: .leading, spacing: 28) {
                    MyDayPost(model: model, today: today)
                    ForEach(model.visibleFriendDays) { friendDay in
                        FriendPost(friendDay: friendDay, whim: model.whim(for: friendDay)) {
                            Task { await model.toggleNice(friendDay) }
                        }
                    }
                }
                .padding(.top, 20)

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
        .scrollEdgeEffectStyle(.hard, for: .top)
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
                    .whimsType(.bodyMedium)
                    .fontWeight(.medium)
                    .foregroundStyle(Palette.ink.opacity(0.55))
            }
            HStack(alignment: .center, spacing: Spacing.small) {
                CharacterView(kind: whim.kind, mood: done ? .done : .waiting, grey: !done)
                    .frame(width: 64, height: 64)
                Text(whim.text)
                    .whimsType(.title2)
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
                    PostHeader(person: model.me, line: "You \(model.whimDone(mine.done.whimID))", time: mine.done.at.relative())
                    if let note = mine.note { NoteBody(note: note, kind: feedDay.whim.kind) }
                }
            }
            ForEach(feedDay.friends) { friendDay in
                if feedDay.notesOpen {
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
                PostHeader(person: model.me, line: "You \(today.whim.done)", time: done.at.shortTime) {
                    Menu {
                        Button(today.note == nil ? "Add a note" : "Edit note", systemImage: "pencil") { model.sheet = .note }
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
                        model.sheet = .note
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
