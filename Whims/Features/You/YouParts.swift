import PhotosUI
import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

extension WhimDay: @retroactive Identifiable {
    public var id: Self { self }
}

/// Your photo and name. Tap the name to change it right there; tap the photo to pick a new one.
struct ProfileHeader: View {
    @Binding var me: Person
    @Environment(\.services) private var services
    @State private var editing = false
    @State private var draft = ""
    @State private var pickerItem: PhotosPickerItem?
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: Spacing.small) {
            PhotosPicker(selection: $pickerItem, matching: .images) {
                FriendFace(size: 88) { RefImage(ref: me.avatar) }
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                            .frame(width: 26, height: 26)
                            .glassEffect(.regular, in: .circle)
                            .offset(x: 2, y: 2)
                            .accessibilityHidden(true)
                    }
            }
            .accessibilityLabel("Change photo")
            ZStack {
                if editing {
                    TextField("Your name", text: $draft)
                        .whimsType(.title1)
                        .multilineTextAlignment(.center)
                        .focused($focused)
                        .submitLabel(.done)
                        .onSubmit(commit)
                        .textInputAutocapitalization(.words)
                } else {
                    Button {
                        draft = me.name
                        editing = true
                        focused = true
                    } label: {
                        Text(me.name).whimsType(.title1)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Change your name")
                }
            }
            .animation(.smooth(duration: 0.2), value: editing)
        }
        .frame(maxWidth: .infinity)
        .onChange(of: focused) { _, isFocused in if !isFocused, editing { commit() } }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                guard let data = try? await item.loadTransferable(type: Data.self),
                      let ref = try? services.photos.save(data) else { return }
                try? await services.account.setAvatar(ref)
                me.avatar = ref
            }
        }
    }

    private func commit() {
        let name = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        editing = false
        guard !name.isEmpty, name != me.name else { return }
        me.name = name
        Task { try? await services.account.setName(name) }
    }
}

/// A day, as a sheet: the whim, how many people did it and how it usually felt, then your note
/// and your friends'. Friends' notes open only if you did it that day too.
struct DaySheet: View {
    let day: WhimDay
    @Environment(\.services) private var services
    @State private var record: DayRecord?
    @State private var friendDays: [FriendDay] = []
    @State private var me: Person = FakeBackend.justin

    var body: some View {
        let whim = record.flatMap { services.schedule.whim(id: $0.done.whimID) } ?? services.schedule.dailyWhims(for: day).main
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xLarge) {
                // The whim, centered, as the title of the day.
                VStack(spacing: Spacing.xSmall) {
                    Text(day.longTitle)
                        .font(FeedType.meta())
                        .foregroundStyle(Palette.ink.opacity(0.5))
                    CharacterView(kind: whim.kind, mood: record == nil ? .waiting : .done, grey: record == nil, reveal: true)
                        .frame(width: 120, height: 110)
                    Text(whim.text)
                        .whimsType(.whim)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
                if let record {
                    VStack(alignment: .leading, spacing: Spacing.xSmall) {
                        PostHeader(person: me, line: "You", time: record.done.at.shortTime)
                        if let note = record.note {
                            NoteBody(note: note, kind: whim.kind).padding(.leading, FeedType.column)
                        }
                    }
                }
                stats
                feelings(whim)
                if record != nil {
                    ForEach(friendDays) { friendDay in
                        if friendDay.note?.hasContent == true {
                            FriendPost(friendDay: friendDay, whim: whim) {}
                        } else {
                            DidItRow(friendDay: friendDay, whim: whim)
                        }
                    }
                } else if !friendDays.isEmpty {
                    Label("Notes open on days you did the whim too.", systemImage: "lock")
                        .font(FeedType.meta())
                        .foregroundStyle(Palette.ink.opacity(0.5))
                }
            }
            .padding(.horizontal, Spacing.xLarge)
            .padding(.top, Spacing.xLarge)
            .padding(.bottom, Spacing.xxLarge)
            .foregroundStyle(Palette.ink)
        }
        .presentationDetents([.fraction(0.78), .large])
        .presentationDragIndicator(.visible)
        .task {
            me = await services.account.account().me
            record = await services.days.record(for: day)
            friendDays = await (try? services.friends.friendDays(on: day)) ?? []
        }
    }

    /// Two numbers side by side: everyone, then your friends.
    private var stats: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(spacing: 2) {
                Text(crowd.formatted()).whimsType(.title1)
                Text("people did it").font(FeedType.meta())
            }
            .frame(maxWidth: .infinity)
            if !friendDays.isEmpty {
                Rectangle().fill(Palette.ink.opacity(0.08)).frame(width: 1, height: 52)
                VStack(spacing: 6) {
                    HStack(spacing: -10) {
                        ForEach(friendDays.prefix(4)) { friendDay in
                            FriendFace(size: 34) { RefImage(ref: friendDay.person.avatar) }
                        }
                    }
                    Text(friendLine).font(FeedType.meta())
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, Spacing.medium)
        .accessibilityElement(children: .combine)
    }

    private var friendLine: String {
        switch friendDays.count {
        case 1: "\(friendDays[0].person.firstName) too"
        default: "\(friendDays.count) friends too"
        }
    }

    /// How it felt: the day's top feelings as characters, each drawn bigger the more people felt it.
    private func feelings(_ whim: Whim) -> some View {
        let shares = typicalShares
        let sizes: [CGFloat] = [84, 58, 40]
        return VStack(spacing: Spacing.small) {
            Text("How it felt").font(FeedType.meta(.medium)).foregroundStyle(Palette.ink.opacity(0.55))
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(Array(shares.enumerated()), id: \.element.preset) { rank, share in
                    VStack(spacing: 4) {
                        CharacterView(kind: whim.kind, feeling: share.preset, boils: false)
                            .frame(width: sizes[min(rank, 2)], height: sizes[min(rank, 2)])
                        Text(share.preset.rawValue.capitalized).font(FeedType.meta(.medium))
                        Text("\(Int((share.part * 100).rounded()))%")
                            .font(FeedType.meta())
                            .foregroundStyle(Palette.ink.opacity(0.45))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    /// A stable, believable crowd for the day until the real count comes from the server.
    private var crowd: Int { 1400 + abs((day.year * 372 + day.month * 31 + day.day) * 7919) % 2600 }

    private var typicalShares: [(preset: FeelingPreset, part: CGFloat)] {
        var tally: [FeelingPreset: Int] = [:]
        for friendDay in friendDays {
            if case let .preset(preset) = friendDay.note?.feeling { tally[preset, default: 0] += 2 }
        }
        // Until the server sends real counts, a stable spread seeded by the date.
        for (index, preset) in FeelingPreset.allCases.enumerated() {
            tally[preset, default: 0] += (index * 7 + day.day * 3 + day.month) % 9 + 1
        }
        let top = tally.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key.rawValue < $1.key.rawValue }.prefix(3)
        let total = CGFloat(tally.values.reduce(0, +))
        return top.map { (preset: $0.key, part: CGFloat($0.value) / total) }
    }
}
