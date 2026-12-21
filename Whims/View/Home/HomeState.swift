import SwiftUI
import Combine

enum HomeContentState: Equatable {
    case idle
    case active
    case completed(CompletedWhim)
}

enum HomeFlowState {
    case content
    case pass
    case sweet
}

enum SweetTransitionMode {
    case join
}

struct HomeView: View {
    @Environment(WhimStore.self) private var store
    @Binding var selectedTab: Tab
    @AppStorage("profile_display_name") private var profileDisplayName = ""

    @State private var contentState: HomeContentState = .idle
    @State private var flowState: HomeFlowState = .content

    @State private var peopleCount: Int = 647
    @State private var showReflection = false
    @State private var didSaveReflection = false
    @State private var savedReflectionCompletedWhimID: UUID?
    @State private var showMilestone = false
    @State private var milestoneValue: Int = 0
    @State private var whimOverride: Whim?
    @State private var sweetMode: SweetTransitionMode = .join

    let timer = Timer.publish(every: 3, on: .main, in: .common).autoconnect()

    var todayWhim: Whim {
        whimOverride ?? WhimProvider.whimForDate()
    }

    private var todayCompletedWhim: CompletedWhim? {
        let calendar = Calendar.current
        return store.completedWhims
            .filter { calendar.isDateInToday($0.date) }
            .sorted { $0.date > $1.date }
            .first
    }

    private func completedWhim(withID id: UUID?) -> CompletedWhim? {
        guard let id else { return nil }
        return store.completedWhims.first(where: { $0.id == id })
    }

    private var userDisplayName: String {
        let trimmed = profileDisplayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Friend" : trimmed
    }

    private func openHistoryDestination(targetCompletedWhimID: UUID?) {
        _ = targetCompletedWhimID
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedTab = .history
        }
    }

    var body: some View {
        ZStack {
            switch flowState {
            case .content:
                contentView
                    .transition(.opacity)

            case .pass:
                PassWhimView(
                    currentWhim: todayWhim,
                    date: .now,
                    onSelect: { selected in
                        switchTodayWhim(to: selected)
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                            flowState = .content
                        }
                    },
                    onBack: {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                            flowState = .content
                        }
                    }
                )
                .transition(.move(edge: .trailing).combined(with: .opacity))

            case .sweet:
                SweetTransition(
                    whim: todayWhim,
                    mode: .join
                ) {
                    contentState = .active
                    flowState = .content
                }
                .transition(.opacity)
            }
        }
        .onReceive(timer) { _ in
            withAnimation(.snappy) {
                peopleCount = 647 + Int.random(in: -15...15)
            }
        }
        .onAppear {
            refreshContentState()
            flowState = .content
        }
        .onChange(of: store.completedWhims) {
            refreshContentState()
        }
        .fullScreenCover(isPresented: $showReflection, onDismiss: {
            if didSaveReflection {
                didSaveReflection = false
                if let completed = completedWhim(withID: savedReflectionCompletedWhimID) ?? todayCompletedWhim {
                    contentState = .completed(completed)
                    openHistoryDestination(targetCompletedWhimID: completed.id)
                }
                savedReflectionCompletedWhimID = nil
                flowState = .content
            }
        }) {
            ReflectionSheet(
                whim: todayWhim,
                didSave: $didSaveReflection,
                savedCompletedWhimID: $savedReflectionCompletedWhimID
            )
        }
        .fullScreenCover(isPresented: $showMilestone, onDismiss: {
            withAnimation {
                selectedTab = .history
            }
        }) {
            StreakMilestoneView(milestone: milestoneValue, onDismiss: {
                showMilestone = false
            })
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch contentState {
        case .idle:
            IdleHomeView(
                whim: todayWhim,
                peopleCount: peopleCount,
                userName: userDisplayName,
                onJoin: {
                    Haptics.impact(.medium)
                    sweetMode = .join
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        flowState = .sweet
                    }
                }
            )

        case .active:
            ActiveHomeView(
                whim: todayWhim,
                count: peopleCount,
                userName: userDisplayName,
                onDone: {
                    showReflection = true
                },
                onPass: {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                        flowState = .pass
                    }
                }
            )

        case .completed(let completed):
            CompletedHomeView(
                whim: todayWhim,
                count: peopleCount,
                userName: userDisplayName,
                onOpenCompletedWhim: {
                    openHistoryDestination(targetCompletedWhimID: completed.id)
                }
            )
        }
    }

    private func switchTodayWhim(to whim: Whim) {
        let todayDefault = WhimProvider.whimsForDate(.now).default
        whimOverride = whim.id == todayDefault.id ? nil : whim
    }

    private func refreshContentState() {
        if let completed = todayCompletedWhim {
            contentState = .completed(completed)
        } else if case .active = contentState {
            // Preserve active state once joined, unless a completion exists.
            contentState = .active
        } else {
            contentState = .idle
        }
    }
}
