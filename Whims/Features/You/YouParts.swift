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
        HStack(spacing: Spacing.small) {
            PhotosPicker(selection: $pickerItem, matching: .images) {
                FriendFace(size: 52) { RefImage(ref: me.avatar) }
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                            .frame(width: 20, height: 20)
                            .glassEffect(.regular, in: .circle)
                            .offset(x: 3, y: 3)
                            .accessibilityHidden(true)
                    }
            }
            .accessibilityLabel("Change photo")
            ZStack(alignment: .leading) {
                if editing {
                    TextField("Your name", text: $draft)
                        .whimsType(.title1)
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
                VStack(alignment: .leading, spacing: Spacing.xSmall) {
                    Text(day.longTitle)
                        .font(FeedType.meta())
                        .foregroundStyle(Palette.ink.opacity(0.5))
                    HStack(spacing: Spacing.small) {
                        CharacterView(kind: whim.kind, mood: record == nil ? .waiting : .done, grey: record == nil, reveal: true)
                            .frame(width: 64, height: 64)
                        Text(whim.text).whimsType(.title2)
                    }
                }
                proof(whim)
                if let record {
                    VStack(alignment: .leading, spacing: Spacing.xSmall) {
                        PostHeader(person: me, line: "You", time: record.done.at.shortTime)
                        if let note = record.note {
                            NoteBody(note: note, kind: whim.kind).padding(.leading, FeedType.column)
                        }
                    }
                    ForEach(friendDays) { friendDay in
                        if friendDay.note != nil {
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
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .task {
            me = await services.account.account().me
            record = await services.days.record(for: day)
            friendDays = await (try? services.friends.friendDays(on: day)) ?? []
        }
    }

    /// Who else did it, and how it felt.
    private func proof(_ whim: Whim) -> some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            HStack(spacing: Spacing.small) {
                HStack(spacing: -10) {
                    ForEach(friendDays.prefix(4)) { friendDay in
                        FriendFace(size: 30) { RefImage(ref: friendDay.person.avatar) }
                    }
                }
                Text(proofLine)
                    .font(FeedType.meta())
                    .foregroundStyle(Palette.ink.opacity(0.7))
            }
            HStack(spacing: 0) {
                ForEach(typicalFeelings, id: \.self) { preset in
                    CharacterView(kind: whim.kind, feeling: preset, boils: false).frame(width: 34, height: 34)
                }
                Text("Mostly " + typicalFeelings.map(\.rawValue).joined(separator: ", "))
                    .font(FeedType.meta())
                    .foregroundStyle(Palette.ink.opacity(0.7))
                    .padding(.leading, 4)
            }
            .padding(.leading, -4)
        }
    }

    /// A stable, believable crowd for the day until the real count comes from the server.
    private var crowd: Int { 1400 + abs((day.year * 372 + day.month * 31 + day.day) * 7919) % 2600 }

    private var proofLine: String {
        let names = friendDays.prefix(2).map(\.person.firstName)
        let others = (crowd - names.count).formatted()
        switch names.count {
        case 0: return "\(crowd.formatted()) people did it"
        case 1: return "\(names[0]) and \(others) others did it"
        default: return "\(names[0]), \(names[1]) and \(others) others did it"
        }
    }

    private var typicalFeelings: [FeelingPreset] {
        var tally: [FeelingPreset: Int] = [:]
        for friendDay in friendDays {
            if case let .preset(preset) = friendDay.note?.feeling { tally[preset, default: 0] += 1 }
        }
        let seeded = FeelingPreset.allCases.sorted { ($0.rawValue.count + day.day) % 5 < ($1.rawValue.count + day.day) % 5 }
        for (index, preset) in seeded.enumerated() { tally[preset, default: 0] += max(0, 2 - index) }
        return tally.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key.rawValue < $1.key.rawValue }.prefix(3).map(\.key)
    }
}
