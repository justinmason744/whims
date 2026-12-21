#if DEBUG
import SwiftUI
import WhimsCore
import WhimsUI

/// Design explorations, rendered with the real character drawing so Figma shows exactly what
/// the app would. Launch with `-whims.explore <id>`; ids are listed in `Exploration`.
enum Exploration: String, CaseIterable {
    case youConstellation, youPortrait, youScrapbook, youRibbon
    case crowdCount, crowdPostcards, crowdLive, crowdNames
    case widgetWash, widgetDay, widgetMedium, widgetStep, together
    case lineup

    static var launched: Exploration? {
        UserDefaults.standard.string(forKey: "whims.explore").flatMap(Exploration.init(rawValue:))
    }
}

/// Every body in every mood, big enough to judge faces and blush.
struct CharacterLineup: View {
    var body: some View {
        ZStack {
            Ground()
            VStack(spacing: 18) {
                ForEach(Kind.allCases, id: \.self) { kind in
                    HStack(spacing: 6) {
                        ForEach([CharacterView.Mood.waiting, .holding, .done], id: \.self) { mood in
                            CharacterView(kind: kind, mood: mood, boils: false).frame(width: 118, height: 118)
                        }
                    }
                }
            }
        }
    }
}

struct ExplorationRoot: View {
    let exploration: Exploration

    var body: some View {
        switch exploration {
        case .lineup: CharacterLineup()
        case .youConstellation: YouShell { YouConstellation() }
        case .youPortrait: YouShell { YouPortrait() }
        case .youScrapbook: YouShell { YouScrapbook() }
        case .youRibbon: YouShell { YouRibbon() }
        case .crowdCount: OnboardingShell(step: 4) { CrowdCount() }
        case .crowdPostcards: OnboardingShell(step: 4) { CrowdPostcards() }
        case .crowdLive: OnboardingShell(step: 4) { CrowdLive() }
        case .crowdNames: OnboardingShell(step: 4) { CrowdNames() }
        case .widgetWash: WidgetStage(style: .wash)
        case .widgetDay: WidgetStage(style: .day)
        case .widgetMedium: WidgetStage(style: .medium)
        case .together:
            OnboardingShell(step: 3) { TogetherStep() }
        case .widgetStep:
            OnboardingShell(step: 5, button: "Add the widget", secondary: "Not now", prominent: true) {
                VStack(spacing: 10) {
                    Text("Keep your whim on your Home Screen.").whimsType(.whim)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 500)
            }
        }
    }
}

// MARK: - Shared demo month

struct DemoDay: Identifiable {
    let id: Int
    let kind: Kind
    let feeling: FeelingPreset?
    let photo: String?
    var done: Bool { feeling != nil || photo != nil || DemoMonth.doneOnly.contains(id) }
}

enum DemoMonth {
    static let today = 21
    static let doneOnly: Set<Int> = [10, 19]
    static let kinds: [Kind] = [.sayIt, .wander, .reachOut, .share, .stranger]
    private static let done: [Int: (FeelingPreset?, String?)] = [
        3: (.relieved, nil), 5: (.lucky, nil), 8: (.giddy, nil), 9: (.proud, "n_coffee"),
        10: (nil, nil), 12: (.brave, nil), 14: (.giddy, "n_flowers"), 15: (.relieved, nil),
        16: (.giddy, nil), 17: (.proud, "n_books"), 19: (nil, nil), 20: (.brave, "n_sunset")
    ]

    static let days: [DemoDay] = (1 ... 31).map { day in
        let entry = done[day]
        return DemoDay(id: day, kind: kinds[day % kinds.count], feeling: entry?.0 ?? nil, photo: entry?.1 ?? nil)
    }

    static var doneDays: [DemoDay] { days.filter(\.done) }
    /// December 2026 starts on a Tuesday.
    static let leading = 2
}

// MARK: - Shells: real tab bar and onboarding chrome around each exploration

struct YouShell<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        TabView(selection: .constant(1)) {
            Tab("Today", systemImage: "sun.max", value: 0) { Color.clear }
            Tab("You", systemImage: "person.crop.circle", value: 1) {
                NavigationStack {
                    ScrollView {
                        content
                            .padding(.horizontal, Spacing.medium)
                            .padding(.bottom, 120)
                            .foregroundStyle(Palette.ink)
                    }
                    .scrollEdgeEffectStyle(.soft, for: .top)
                    .background(Ground())
                    .toolbar {
                        ToolbarItemGroup(placement: .topBarTrailing) {
                            Button("Friends", systemImage: "person.2") {}
                            Button("Settings", systemImage: "gearshape") {}
                        }
                    }
                }
            }
        }
        .tint(Palette.ink)
    }
}

struct OnboardingShell<Content: View>: View {
    var step: Int
    var steps = 6
    var button = "Next"
    var secondary: String?
    var prominent = false
    @ViewBuilder let content: Content

    var body: some View {
        ZStack(alignment: .top) {
            Ground()
            content
            VStack(spacing: 0) {
                HStack(spacing: 6) {
                    ForEach(0 ..< steps, id: \.self) { index in
                        Capsule()
                            .fill(Palette.ink.opacity(index <= step ? 0.85 : 0.12))
                            .frame(height: 3)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                HStack {
                    Image(systemName: "info.circle")
                        .font(.system(size: 20))
                        .foregroundStyle(Palette.inkTertiary)
                        .frame(width: 44, height: 44)
                    Spacer()
                    Text("Skip").whimsType(.bodyLarge).frame(height: 44)
                }
                .padding(.horizontal, 12)
                .padding(.top, 2)
                Spacer()
                VStack(spacing: 4) {
                    Button {} label: {
                        Text(button).whimsType(.bodyLarge)
                            .foregroundStyle(prominent ? .white : Palette.ink)
                            .frame(maxWidth: .infinity).frame(height: 40)
                    }
                    .buttonStyle(prominent ? AnyPrimitiveButtonStyle(.glassProminent) : AnyPrimitiveButtonStyle(.glass))
                    .controlSize(.large)
                    if let secondary {
                        Text(secondary).whimsType(.bodyLarge).frame(height: 40)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, secondary == nil ? 44 : 12)
            }
            .foregroundStyle(Palette.ink)
        }
    }
}

/// Lets one button switch between glass styles.
struct AnyPrimitiveButtonStyle: PrimitiveButtonStyle {
    private let make: (Configuration) -> AnyView
    init(_ style: some PrimitiveButtonStyle) { make = { AnyView(style.makeBody(configuration: $0)) } }
    func makeBody(configuration: Configuration) -> some View { make(configuration) }
}

/// One widget centered on black, at its real size, for cropping onto a real Home Screen.
struct WidgetStage: View {
    let style: WhimWidgetView.Style

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            WhimWidgetView(
                whim: Schedule.bundled.dailyWhims(for: WhimDay(now: .now)).main,
                style: style,
                weekday: WhimDay(now: .now).date.formatted(.dateTime.weekday(.wide)),
                friends: ["a_maya", "a_sam", "a_leo"]
            )
            .position(x: 201, y: 437)
        }
        .ignoresSafeArea()
    }
}

/// Name and face, the header every You layout shares.
struct YouHeader: View {
    var body: some View {
        HStack(spacing: Spacing.small) {
            FriendFace(size: 48) { Image("a_justin").resizable().scaledToFill() }
            Text("Justin").whimsType(.title1)
        }
    }
}
#endif
