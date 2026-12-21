import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

struct TodayView: View {
    @Bindable var model: TodayModel
    @Environment(\.services) private var services

    var body: some View {
        NavigationStack {
            ZStack {
                Ground(holdGlow: model.holdProgress)
                if let today = model.today {
                    if today.isDone {
                        TodayDoneView(model: model, today: today)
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
            .animation(.easeInOut(duration: 0.5), value: model.isDone)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if model.canUndo() {
                            Button("I didn't do it", systemImage: "arrow.uturn.backward") {
                                Task { await model.undoDone() }
                            }
                        }
                        Button("Keep on Lock Screen", systemImage: "iphone") {}
                        Button("Show my code", systemImage: "qrcode") { model.sheet = .code }
                    } label: {
                        Image(systemName: "ellipsis")
                    }
                    .accessibilityLabel("More")
                }
            }
            .navigationTitle(model.today?.day.longTitle ?? "")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task { await model.load(services) }
        .sheet(item: $model.sheet, onDismiss: {
            Task { await model.doneFlowFinished() }
        }, content: { sheet in
            switch sheet {
            case .note:
                NoteSheet(model: model)
            case .signIn:
                SignInSheet(model: model)
            case .code:
                YourCodeView(whim: model.whim)
            }
        })
    }
}

// MARK: Not done

private struct TodayOpenView: View {
    @Bindable var model: TodayModel
    let today: Today
    @State private var dragOffset: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            ZStack {
                OrbitFaces(people: model.friendDays.map(\.person))
                VStack(spacing: Spacing.large) {
                    CharacterView(kind: today.whim.kind, mood: model.holdProgress > 0 ? .holding : .waiting)
                        .frame(width: 132, height: 132)
                        .scaleEffect(model.blooming && !reduceMotion ? 1.18 : 1)
                        .animation(Motion.holdSpring.standard, value: model.blooming)
                    Text(today.whim.text)
                        .whimsType(.whim)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 270, minHeight: 66)
                        .id(today.whim.id)
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .move(edge: .top).combined(with: .opacity)
                        ))
                    PageDots(count: 2, selected: today.whim.id == today.daily.main.id ? 0 : 1)
                }
                .offset(x: dragOffset * 0.25)
            }
            .frame(height: 400)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 20)
                    .onChanged { dragOffset = $0.translation.width }
                    .onEnded { value in
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            if abs(value.translation.width) > 60 { model.switchWhim() }
                            dragOffset = 0
                        }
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

/// Friends who are done today circle slowly around the whim.
private struct OrbitFaces: View {
    let people: [Person]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let slots: [(CGFloat, CGFloat, CGFloat)] = [
        (-130, -120, 52), (125, -132, 48), (138, 40, 50), (-140, 52, 42), (20, -175, 40)
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(Array(people.prefix(slots.count).enumerated()), id: \.element.id) { index, person in
                    let (x, y, size) = slots[index]
                    let drift = reduceMotion ? 0 : CGFloat(sin(time / 3 + Double(index) * 1.7)) * 6
                    FriendFace(size: size) { RefImage(ref: person.avatar) }
                        .offset(x: x + drift, y: y + CGFloat(cos(time / 3.4 + Double(index))) * (reduceMotion ? 0 : 5))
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

// MARK: Done

private struct TodayDoneView: View {
    @Bindable var model: TodayModel
    let today: Today

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xLarge) {
                HStack(spacing: Spacing.small) {
                    CharacterView(kind: today.whim.kind, mood: .done)
                        .frame(width: 48, height: 48)
                    Text(today.whim.text)
                        .whimsType(.title2)
                        .foregroundStyle(Palette.ink)
                }
                .padding(.top, Spacing.xSmall)

                MyDayPost(model: model, today: today)

                ForEach(model.visibleFriendDays) { friendDay in
                    if friendDay.note != nil {
                        FriendPost(friendDay: friendDay, kind: today.whim.kind) {
                            Task { await model.toggleNice(friendDay) }
                        }
                    } else {
                        DidItRow(person: friendDay.person, kind: today.whim.kind)
                    }
                }

                EndOfFriends(hasFriends: !model.friendDays.isEmpty, tomorrow: model.tomorrowTime)
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.bottom, Spacing.xxLarge)
        }
        .scrollEdgeEffectStyle(.soft, for: .top)
    }
}

private struct MyDayPost: View {
    @Bindable var model: TodayModel
    let today: Today

    var body: some View {
        if let note = today.note {
            VStack(alignment: .leading, spacing: Spacing.small) {
                PostHeader(person: model.me, time: today.done?.at.shortTime ?? "") {
                    Menu {
                        Button("Edit note", systemImage: "pencil") { model.sheet = .note }
                        Button("Delete note", systemImage: "trash", role: .destructive) {
                            Task { await model.deleteNote() }
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .accessibilityLabel("Note options")
                }
                NoteBody(note: note, kind: today.whim.kind)
                if note.audience == .onlyMe {
                    Label("Only you can see this note", systemImage: "lock")
                        .whimsType(.caption)
                        .foregroundStyle(Palette.inkSecondary)
                }
            }
        } else {
            Button {
                model.sheet = .note
            } label: {
                HStack(spacing: Spacing.small) {
                    Image(systemName: "plus").accessibilityHidden(true)
                    Text("Add a note")
                        .whimsType(.bodyLarge)
                    Spacer()
                    Text("Photo, one line, a feeling")
                        .whimsType(.caption)
                        .foregroundStyle(Palette.inkSecondary)
                }
                .padding(Spacing.medium)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            .foregroundStyle(Palette.ink)
        }
    }
}

struct PostHeader<Trailing: View>: View {
    let person: Person
    let time: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: Spacing.xSmall) {
            FriendFace(size: 30) { RefImage(ref: person.avatar) }
            Text(person.name == FakeBackend.alex.name ? "You" : person.name)
                .whimsType(.bodyMedium)
                .fontWeight(.medium)
                .foregroundStyle(Palette.ink)
            Text(time)
                .whimsType(.caption)
                .foregroundStyle(Palette.inkSecondary)
            Spacer()
            trailing
        }
    }
}

extension PostHeader where Trailing == EmptyView {
    init(person: Person, time: String) {
        self.init(person: person, time: time) { EmptyView() }
    }
}

/// A note's line and photo, or its card when there's no photo.
struct NoteBody: View {
    let note: Note
    let kind: Kind

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            if let line = note.line {
                Text(line)
                    .whimsType(.bodyLarge)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let photo = note.photo {
                RefImage(ref: photo)
                    .aspectRatio(1, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.large, style: .continuous))
                    .overlay(alignment: .bottomTrailing) {
                        if let feeling = note.feeling {
                            CharacterView(kind: kind, feeling: feeling.face, boils: false)
                                .frame(width: 56, height: 56)
                                .padding(Spacing.xSmall)
                        }
                    }
            } else if let feeling = note.feeling {
                NoteCard(feeling: feeling)
            }
        }
    }
}

/// The auto-made card when a note has a feeling but no photo: the feeling's paint, its face.
struct NoteCard: View {
    let feeling: Feeling

    var body: some View {
        let ramp = Palette.ramp(for: feeling)
        HStack(spacing: Spacing.small) {
            CharacterView(kind: .stranger, feeling: feeling.face, boils: false)
                .frame(width: 44, height: 44)
            Text("Felt \(feeling.name)")
                .whimsType(.bodyMedium)
                .foregroundStyle(ramp.deep)
            Spacer()
        }
        .padding(Spacing.small)
        .background(ramp.wash, in: RoundedRectangle(cornerRadius: Radius.medium, style: .continuous))
    }
}

struct FriendPost: View {
    let friendDay: FriendDay
    let kind: Kind
    let onNice: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            PostHeader(person: friendDay.person, time: friendDay.done.at.relative())
            if let note = friendDay.note {
                NoteBody(note: note, kind: kind)
            }
            HStack(spacing: Spacing.xSmall) {
                Button(action: onNice) {
                    Image(systemName: friendDay.isNicedByMe ? "heart.fill" : "heart")
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.glass)
                .accessibilityLabel(friendDay.isNicedByMe ? "Nice sent" : "Send a nice")
                .sensoryFeedback(.impact(weight: .light), trigger: friendDay.isNicedByMe)
                Button {} label: {
                    Label("Reply", systemImage: "arrowshape.turn.up.left")
                        .whimsType(.caption)
                }
                .buttonStyle(.glass)
            }
            .foregroundStyle(Palette.ink)
        }
    }
}

struct DidItRow: View {
    let person: Person
    let kind: Kind

    var body: some View {
        HStack(spacing: Spacing.xSmall) {
            FriendFace(size: 30) { RefImage(ref: person.avatar) }
            Text("\(person.name) did it, no note")
                .whimsType(.bodyMedium)
                .foregroundStyle(Palette.ink)
            Spacer()
            CharacterView(kind: kind, mood: .done, boils: false)
                .frame(width: 32, height: 32)
        }
    }
}

private struct EndOfFriends: View {
    let hasFriends: Bool
    let tomorrow: String
    @Environment(\.services) private var services
    @State private var invite: URL?

    var body: some View {
        VStack(spacing: Spacing.small) {
            if hasFriends {
                Text("That's everyone. Tomorrow's whim comes at \(tomorrow).")
                    .whimsType(.caption)
                    .foregroundStyle(Palette.inkSecondary)
            } else {
                Text("Whims is better with a few friends.")
                    .whimsType(.bodyMedium)
                    .foregroundStyle(Palette.ink)
                if let invite {
                    ShareLink(item: invite) {
                        Text("Invite friends").whimsType(.bodyLarge).padding(.horizontal, Spacing.small)
                    }
                    .buttonStyle(.glassProminent)
                    .foregroundStyle(.white)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .padding(.top, Spacing.medium)
        .task { invite = await services.account.inviteLink() }
    }
}
