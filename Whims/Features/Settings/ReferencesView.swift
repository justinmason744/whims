import SwiftUI
import WhimsCore
import WhimsUI

/// The research behind whims, as a small reward for finding it: one chapter per study, each with
/// a drawn "what people expected / what happened" pair that comes to life as it scrolls in.
struct ReferencesView: View {
    struct Study: Identifiable {
        let id: Int
        let kind: Kind
        let finding: String
        let tried: String
        let found: String
        let forYou: String
        let authors: String
        let place: String
        let year: String
        let link: URL
    }

    // swiftlint:disable line_length
    // Each study is a few sentences of copy; keeping a sentence on one line keeps it readable.
    static let studies: [Study] = [
        Study(
            id: 1, kind: .reachOut,
            finding: "Reaching out means more than you think.",
            tried: "People sent a short note, a text or a small gift to someone they hadn't talked to in a while, then guessed how much it would be appreciated.",
            found: "Every time, the people who reached out guessed too low. The surprise of hearing from someone is a big part of why it lands, especially with people you're not that close to.",
            forYou: "The text you keep not sending will probably be the best part of their day.",
            authors: "Liu, Rim, Min and Min", place: "University of Pittsburgh", year: "2023",
            link: URL(string: "https://doi.org/10.1037/pspi0000402")!
        ),
        Study(
            id: 2, kind: .sayIt,
            finding: "A thank-you is never as awkward as it feels.",
            tried: "People wrote a letter of thanks to someone who mattered to them, then predicted how happy, surprised and awkward the other person would feel.",
            found: "People who got the letters were much happier and far less weirded out than the writers expected. Writers mostly worried about saying it well. Readers didn't care about the wording.",
            forYou: "Say it plainly. It doesn't need to be good to be good.",
            authors: "Kumar and Epley", place: "UT Austin and the University of Chicago", year: "2018",
            link: URL(string: "https://doi.org/10.1177/0956797618772506")!
        ),
        Study(
            id: 3, kind: .stranger,
            finding: "Strangers are nicer to talk to than you'd guess.",
            tried: "Commuters on Chicago trains and buses were asked to talk to the person next to them, sit alone, or do whatever they normally do.",
            found: "The talkers had the best ride, even though almost everyone predicted they'd enjoy sitting alone more. People assume others don't want to chat. Mostly, they do.",
            forYou: "The person in line is probably hoping someone says something.",
            authors: "Epley and Schroeder", place: "University of Chicago", year: "2014",
            link: URL(string: "https://doi.org/10.1037/a0037323")!
        ),
        Study(
            id: 4, kind: .share,
            finding: "Small kind acts lift your own mood too.",
            tried: "Researchers gathered 27 experiments, about 4,000 people in all, where someone was asked to do kind things and their own wellbeing was measured.",
            found: "Doing kind things reliably made people feel better themselves. The effect is modest, not magic, and it showed up across very different kinds of kindness.",
            forYou: "A whim is a little for them and a little for you.",
            authors: "Curry and colleagues", place: "University of Oxford", year: "2018",
            link: URL(string: "https://doi.org/10.1016/j.jesp.2018.02.014")!
        ),
        Study(
            id: 5, kind: .wander,
            finding: "Variety keeps the good feeling going.",
            tried: "People who'd made a positive change in their lives were followed for months to see whose good mood lasted.",
            found: "The boost faded for people whose days stayed the same. It lasted for people who kept noticing new things. Doing the same nice thing every day wears off.",
            forYou: "That's why every whim is different, and why tomorrow's will be too.",
            authors: "Sheldon and Lyubomirsky", place: "University of Missouri and UC Riverside", year: "2012",
            link: URL(string: "https://doi.org/10.1177/0146167212436400")!
        )
    ]
    // swiftlint:enable line_length

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Intro()
                    .padding(.bottom, 56)
                ForEach(Self.studies) { study in
                    Chapter(study: study, count: Self.studies.count)
                        .padding(.bottom, 72)
                }
                Outro()
                    .padding(.bottom, 80)
            }
            .padding(.horizontal, Spacing.large)
            .foregroundStyle(Palette.ink)
        }
        .scrollEdgeEffectStyle(.soft, for: .top)
        .background(Ground())
        .navigationTitle("Why whims work")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// All five characters waking up together: you found the secret page.
private struct Intro: View {
    @State private var shown = false

    var body: some View {
        VStack(spacing: Spacing.medium) {
            HStack(spacing: -8) {
                ForEach(Array(Kind.allCases.enumerated()), id: \.offset) { index, kind in
                    CharacterView(kind: kind, mood: .done, reveal: shown, revealDelay: 0.2 + Double(index) * 0.22)
                        .frame(width: 68, height: 68)
                        .offset(y: index % 2 == 0 ? 6 : -6)
                        .opacity(shown ? 1 : 0)
                }
            }
            .padding(.top, Spacing.large)
            Text("You found the science part.")
                .whimsType(.whim)
                .multilineTextAlignment(.center)
            Text("Every whim is built on research about small moments between people. Here's what it found, in plain words.")
                .whimsType(.bodyMedium)
                .foregroundStyle(Palette.ink.opacity(0.65))
                .multilineTextAlignment(.center)
        }
        .onAppear { shown = true }
        .sensoryFeedback(.success, trigger: shown)
    }
}

private struct Chapter: View {
    let study: ReferencesView.Study
    let count: Int
    @State private var visible = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            ExpectedVersusReal(kind: study.kind, visible: visible)
                .frame(height: 190)
                .visualEffect { content, proxy in
                    content.offset(y: max(-24, min(24, proxy.frame(in: .scrollView).minY * -0.05)))
                }
            Text("\(study.id) of \(count)")
                .whimsType(.caption)
                .foregroundStyle(Palette.ramp(for: study.kind).deep)
            Text(study.finding)
                .whimsType(.title1)
                .fixedSize(horizontal: false, vertical: true)
            paragraph("What they did", study.tried)
            paragraph("What they found", study.found)
            Text(study.forYou)
                .whimsType(.bodyLarge)
                .fontWeight(.medium)
                .padding(Spacing.medium)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    Palette.ramp(for: study.kind).wash.opacity(0.8),
                    in: RoundedRectangle(cornerRadius: Radius.medium, style: .continuous)
                )
            Button {
                openURL(study.link)
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(study.authors), \(study.place), \(study.year)")
                        .whimsType(.caption)
                        .multilineTextAlignment(.leading)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .semibold))
                        .accessibilityHidden(true)
                }
                .foregroundStyle(Palette.ink.opacity(0.6))
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens the study")
        }
        .onScrollVisibilityChange(threshold: 0.35) { isVisible in
            if isVisible { visible = true }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: visible)
    }

    private func paragraph(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .whimsType(.bodyMedium)
                .fontWeight(.medium)
            Text(body)
                .whimsType(.bodyMedium)
                .foregroundStyle(Palette.ink.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// The finding, drawn: what people expected (small, grey) next to what happened (big, painted, alive).
private struct ExpectedVersusReal: View {
    let kind: Kind
    let visible: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: Spacing.large) {
            VStack(spacing: 6) {
                CharacterView(kind: kind, mood: .waiting, boils: false, grey: true, reveal: visible)
                    .frame(width: 84, height: 84)
                Text("What people expected")
                    .whimsType(.caption)
                    .foregroundStyle(Palette.ink.opacity(0.5))
            }
            .opacity(visible ? 1 : 0)
            VStack(spacing: 6) {
                CharacterView(kind: kind, mood: .done, reveal: visible, revealDelay: 0.7)
                    .frame(width: 150, height: 150)
                    .scaleEffect(visible ? 1 : 0.6)
                    .animation(.spring(duration: 0.9, bounce: 0.35).delay(0.6), value: visible)
                Text("What happened")
                    .whimsType(.caption)
                    .fontWeight(.medium)
            }
            .opacity(visible ? 1 : 0)
        }
        .frame(maxWidth: .infinity)
        .animation(.easeOut(duration: 0.5), value: visible)
    }
}

private struct Outro: View {
    var body: some View {
        VStack(spacing: Spacing.small) {
            CharacterView(kind: .reachOut, mood: .done, reveal: true)
                .frame(width: 96, height: 96)
            Text("That's the research.")
                .whimsType(.title2)
            Text("The rest happens out there.")
                .whimsType(.bodyMedium)
                .foregroundStyle(Palette.ink.opacity(0.65))
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
    }
}
