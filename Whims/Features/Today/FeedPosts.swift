import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// Who did it and what they did: "Maya complimented a stranger."
struct PostHeader<Trailing: View>: View {
    let person: Person
    let line: String
    let time: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            FriendFace(size: 36) { RefImage(ref: person.avatar) }
            (Text(line) + Text("  " + time).foregroundStyle(Palette.ink.opacity(0.45)).font(Allo.font(
                .regular,
                size: 13,
                relativeTo: .footnote
            )))
            .whimsType(.bodyMedium)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            trailing
        }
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
            }
            if let feeling = note.feeling {
                FeelingTag(feeling: feeling, kind: kind)
            }
        }
    }
}

/// "Feeling giddy", with the feeling's own face and paint.
struct FeelingTag: View {
    let feeling: Feeling
    let kind: Kind

    var body: some View {
        HStack(spacing: 4) {
            CharacterView(kind: kind, wearing: feeling, boils: false)
                .frame(width: 40, height: 40)
            Text("Feeling \(feeling.name)")
                .whimsType(.bodyMedium)
                .fontWeight(.medium)
                .foregroundStyle(Palette.paint(for: feeling).deep)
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
        VStack(alignment: .leading, spacing: Spacing.small) {
            PostHeader(
                person: friendDay.person,
                line: "\(friendDay.person.firstName) \(whim?.done ?? "did the whim")",
                time: friendDay.done.at.relative()
            ) {
                Button(action: onNice) {
                    Image(systemName: friendDay.isNicedByMe ? "heart.fill" : "heart")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(friendDay.isNicedByMe ? Color(red: 1, green: 0.23, blue: 0.4) : Palette.ink.opacity(0.5))
                        .contentTransition(.symbolEffect(.replace))
                        .symbolEffect(.bounce, value: friendDay.isNicedByMe)
                        .frame(width: 40, height: 40)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(friendDay.isNicedByMe ? "Liked" : "Like")
                .sensoryFeedback(.impact(weight: .light), trigger: friendDay.isNicedByMe)
            }
            if let note = friendDay.note {
                NoteBody(note: note, kind: whim?.kind ?? .stranger)
                    .padding(.leading, 46)
            }
        }
    }
}

/// Someone who did it but left no note: what they did, and their character.
struct DidItRow: View {
    let friendDay: FriendDay
    let whim: Whim?

    var body: some View {
        HStack(spacing: 10) {
            FriendFace(size: 36) { RefImage(ref: friendDay.person.avatar) }
            Text("\(friendDay.person.firstName) \(whim?.done ?? "did the whim")")
                .whimsType(.bodyMedium)
                .foregroundStyle(Palette.ink)
            Spacer(minLength: 0)
            Group {
                if let feeling = friendDay.note?.feeling {
                    CharacterView(kind: whim?.kind ?? .stranger, wearing: feeling, boils: false)
                } else {
                    CharacterView(kind: whim?.kind ?? .stranger, mood: .done, boils: false)
                }
            }
            .frame(width: 40, height: 40)
        }
    }
}
