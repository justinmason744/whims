import SwiftUI
import WhimsUI

@main
struct WhimsApp: App {
    @State private var app = AppModel()

    init() {
        Allo.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
                .environment(\.services, app.services)
                .tint(Palette.ink)
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        #if DEBUG
        if let exploration = Exploration.launched {
            ExplorationRoot(exploration: exploration)
        } else {
            stages
        }
        #else
        stages
        #endif
    }

    private var stages: some View {
        ZStack {
            switch app.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .firstWhim:
                FirstWhimSplash()
                    .transition(.opacity)
            case .main:
                MainTabs()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.45), value: app.stage)
        .id(app.generation)
    }
}

struct MainTabs: View {
    enum TabID: Hashable { case today, you }

    @Environment(AppModel.self) private var app
    @State private var selection: TabID = .today
    @State private var today = TodayModel()

    var body: some View {
        TabView(selection: $selection) {
            Tab("Today", systemImage: "sun.max", value: .today) {
                TodayView(model: today)
                    .onAppear { today.isNewcomer = app.cameThroughOnboarding }
            }
            Tab("You", systemImage: "person.crop.circle", value: .you) {
                YouView()
            }
        }
    }
}
