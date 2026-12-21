import SwiftUI

@main
struct WhimsApp: App {
    @State private var store: WhimStore
    @AppStorage("has_completed_onboarding") private var hasCompletedOnboarding = false
    @AppStorage("profile_display_name") private var profileDisplayName = ""

    init() {
        let initialStore = WhimStore()
        #if DEBUG
        initialStore.seedIfEmpty()
        #endif
        _store = State(initialValue: initialStore)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
                    MainTabView()
                } else {
                    OnboardingFlowView(
                        initialName: profileDisplayName,
                        onComplete: { name in
                            profileDisplayName = name
                            hasCompletedOnboarding = true
                        }
                    )
                }
            }
            .environment(store)
        }
    }
}
