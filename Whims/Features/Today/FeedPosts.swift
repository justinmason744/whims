import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// The feed uses two sizes only: 15pt for who, when and how it felt; 17pt for what someone wrote.
enum FeedType {
    /// The whim itself: the line size, one weight up.
    static let whim = Allo.font(.medium, size: 17, relativeTo: .body)
    static func meta(_ weight: Allo.Weight = .regular) -> Font { Allo.font(weight, size: 15, relativeTo: .subheadline) }
    static var line: Font { Allo.font(.regular, size: 17, relativeTo: .body) }
    /// Where a post's words and photo start: after the face and its gap.
    static let column: CGFloat = 46
}

/// Who did it, and when: "Maya  2h". The day's whim is already pinned above, so it isn't repeated.
struct PostHeader<Trailing: View>: View {
    let person: Person
    let line: String
    let time: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            FriendFace(size: 36) { RefImage(ref: person.avatar) }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(line).font(FeedType.meta(.medium)).foregroundStyle(Palette.ink)
                Text(time).font(FeedType.meta()).foregroundStyle(Palette.ink.opacity(0.4))
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            trailing
        }
        .frame(minHeight: 40)
    }
}

extension PostHeader where Trailing == EmptyView {
    init(person: Person, line: String, time: String) {
        self.init(person: person, line: line, time: time) { EmptyView() }
    }
}

extension TodayModel {
    /// "complimented a stranger" for a whim ID, for your own past posts.
    func whimDone(_ id: Whim.ID) -> String {
        whimByID(id)?.done ?? "did the whim"
    }
}

/// A note's line and photo, or its feeling card when there's no photo.
struct NoteBody: View {
    let note: Note
    let kind: Kind

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            if let photo = note.photo {
                RefImage(ref: photo)
                    .aspectRatio(1, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.small, style: .continuous))
            }
            if let line = note.line {
                Text(line)
                    .font(FeedType.line)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let feeling = note.feeling {
                FeelingTag(feeling: feeling, kind: kind)
            }
        }
    }
}

/// "Feeling giddy", quietly: the feeling's small character and the word, in the same grey as the time.
struct FeelingTag: View {
    let feeling: Feeling
    let kind: Kind

    var body: some View {
        HStack(spacing: 2) {
            CharacterView(kind: kind, wearing: feeling, boils: false)
                .frame(width: 30, height: 30)
            Text("Feeling \(feeling.name)")
                .font(FeedType.meta())
                .foregroundStyle(Palette.ink.opacity(0.55))
        }
        .padding(.leading, -6)
    }
}

/// Kept for the You calendar's day view.
struct NoteCard: View {
    let feeling: Feeling

    var body: some View {
        FeelingTag(feeling: feeling, kind: .stranger)
    }
}

struct FriendPost: View {
    let friendDay: FriendDay
    let whim: Whim?
    let onNice: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xSmall) {
            PostHeader(person: friendDay.person, line: friendDay.person.firstName, time: friendDay.done.at.relative()) {
                HeartButton(isOn: friendDay.isNicedByMe, action: onNice)
            }
            if let note = friendDay.note {
                NoteBody(note: note, kind: whim?.kind ?? .stranger)
                    .padding(.leading, FeedType.column)
            }
        }
    }
}

/// A heart that fills like ink: the outline turns pink, then pink floods in from the middle.
struct HeartButton: View {
    let isOn: Bool
    let action: () -> Void
    private static let pink = Color(red: 1, green: 0.25, blue: 0.42)

    var body: some View {
        Button(action: action) {
            ZStack {
                Image(systemName: "heart.fill")
                    .foregroundStyle(Self.pink)
                    .scaleEffect(isOn ? 1 : 0.1)
                    .opacity(isOn ? 1 : 0)
                    .animation(isOn ? .spring(duration: 0.42, bounce: 0.3).delay(0.06) : .easeOut(duration: 0.18), value: isOn)
                Image(systemName: "heart")
                    .foregroundStyle(isOn ? Self.pink : Palette.ink.opacity(0.45))
                    .animation(.easeOut(duration: 0.12), value: isOn)
            }
            .font(.system(size: 24, weight: .regular))
            .scaleEffect(isOn ? 1.0 : 1)
            .phaseAnimator([false, true], trigger: isOn) { content, phase in
                content.scaleEffect(phase && isOn ? 1.12 : 1)
            } animation: { _ in .spring(duration: 0.3, bounce: 0.4) }
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isOn ? "Liked" : "Like")
        .sensoryFeedback(.impact(weight: .light), trigger: isOn)
    }
}

/// Someone who did it but left no note: their name, when, and how it felt if they said.
struct DidItRow: View {
    let friendDay: FriendDay
    let whim: Whim?
    /// On a friend's own profile their name is already the title.
    var showsName = true

    var body: some View {
        // Says what they did, in the whim's own words: "Sam complimented a stranger."
        HStack(alignment: .top, spacing: 10) {
            FriendFace(size: 36) { RefImage(ref: friendDay.person.avatar) }
            VStack(alignment: .leading, spacing: 2) {
                Text(sentence)
                    .font(FeedType.meta(.medium))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    Text(friendDay.done.at.relative()).foregroundStyle(Palette.ink.opacity(0.4))
                    if let feeling = friendDay.note?.feeling {
                        CharacterView(kind: whim?.kind ?? .stranger, wearing: feeling, boils: false)
                            .frame(width: 22, height: 22)
                            .accessibilityHidden(true)
                        Text("Feeling \(feeling.name)").foregroundStyle(Palette.ink.opacity(0.55))
                    }
                }
                .font(FeedType.meta())
            }
            .padding(.top, 8)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private var sentence: String {
        let did = whim.flatMap { $0.done.isEmpty ? nil : $0.done } ?? "did the whim"
        let line = showsName ? "\(friendDay.person.firstName) \(did)" : did.prefix(1).uppercased() + did.dropFirst()
        return line + "."
    }
}
