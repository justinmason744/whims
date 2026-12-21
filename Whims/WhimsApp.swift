import SwiftUI
import WhimsUI

@main
struct WhimsApp: App {
    init() {
        Allo.register()
    }

    var body: some Scene {
        WindowGroup {
            TodayPlaceholderView()
        }
    }
}
