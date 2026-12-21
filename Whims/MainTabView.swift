import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .whims

    var body: some View {
        Group {
            switch selectedTab {
            case .history:
                HistoryView()
            case .whims:
                HomeView(selectedTab: $selectedTab)
            case .profile:
                ProfileView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whimBlueBg.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}
