import SwiftUI

enum HomeLayoutMode {
    case idle
    case active
    case completed
}

struct HomeModeLayoutView: View {
    let mode: HomeLayoutMode
    let whim: Whim
    let userName: String
    let peopleCount: Int

    var onPrimaryAction: () -> Void
    var onSecondaryAction: (() -> Void)? = nil
    var onWhimCardTap: (() -> Void)? = nil

    private var formattedDate: (dayOfWeek: String, monthDay: String) {
        let now = Date()
        let weekdayFormatter = DateFormatter()
        weekdayFormatter.dateFormat = "EEEE"
        let monthDayFormatter = DateFormatter()
        monthDayFormatter.dateFormat = "MMM d"
        return (weekdayFormatter.string(from: now), monthDayFormatter.string(from: now))
    }

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 24)

                whimCard
                    .padding(.horizontal, 24)
                    .padding(.top, 12)

                ZStack(alignment: .bottom) {
                    HillScene()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)

                    overlayContent
                        .zIndex(1)

                    CharacterIllustration(illustrationName: whim.illustration)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .offset(y: -144)
                        .zIndex(2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, -28)
                .clipped()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(backgroundView.ignoresSafeArea())
        }
    }

    @ViewBuilder
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Hey, \(userName)")
                .font(.instrumentSerif(16))
                .foregroundStyle(headerTextColor)

            switch mode {
            case .idle:
                HStack(alignment: .lastTextBaseline) {
                    Text("Today's Whim")
                        .font(.instrumentSerif(30))
                        .foregroundStyle(headerTextColor)

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(formattedDate.dayOfWeek)
                            .instrumentSansFont(12)
                        Text(formattedDate.monthDay)
                            .instrumentSansSemiBoldFont(12)
                    }
                    .foregroundStyle(headerTextColor.opacity(0.72))
                }

            case .active:
                Text("You and \(peopleCount) others are on today’s whim.")
                    .font(.instrumentSerif(26))
                    .foregroundStyle(headerTextColor)
                    .fixedSize(horizontal: false, vertical: true)

            case .completed:
                Text("Today’s whim is complete.")
                    .font(.instrumentSerif(26))
                    .foregroundStyle(headerTextColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var whimCard: some View {
        let card = WhimPaperCard(
            text: whim.text,
            isCompleted: mode == .completed
        )

        if let onWhimCardTap {
            Button {
                Haptics.light()
                onWhimCardTap()
            } label: {
                card
            }
            .buttonStyle(.plain)
            .accessibilityLabel(mode == .completed ? "Open completed whim in Gallery" : "Open whim")
        } else {
            card
        }
    }

    @ViewBuilder
    private var overlayContent: some View {
        switch mode {
        case .idle:
            VStack(spacing: 14) {
                Text("Let's make a difference today.")
                    .font(.instrumentSerif(22))
                    .foregroundStyle(.white.opacity(0.96))

                WhimButton(title: "Join \(peopleCount) others", icon: "arrow.right") {
                    onPrimaryAction()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)

        case .active:
            VStack(spacing: 14) {
                Text("Let's make a difference today.")
                    .font(.instrumentSerif(22))
                    .foregroundStyle(.white.opacity(0.96))

                HStack(spacing: 10) {
                    WhimButton(title: "Reflect", style: .primary, icon: "book") {
                        onPrimaryAction()
                    }
                    .frame(maxWidth: .infinity)

                    Button {
                        onSecondaryAction?()
                    } label: {
                        Text("Swap Whim")
                            .font(.instrumentSansMedium(17))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                Capsule()
                                    .stroke(Color.white, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 18)

        case .completed:
            VStack(spacing: 14) {
                Text("Nice work. Your moment is saved.")
                    .font(.instrumentSerif(22))
                    .foregroundStyle(.white.opacity(0.96))
                    .multilineTextAlignment(.center)

                WhimButton(title: "See today’s reflection", icon: "book") {
                    onPrimaryAction()
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 18)
        }
    }

    @ViewBuilder
    private var backgroundView: some View {
        if mode == .completed {
            LinearGradient(
                colors: [Color(hex: "0E5D85"), Color(hex: "024A6D")],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            Color.whimBlueBg
        }
    }

    private var headerTextColor: Color {
        mode == .completed ? Color.white.opacity(0.95) : Color.whimNearBlack
    }
}
