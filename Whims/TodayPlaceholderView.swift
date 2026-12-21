import SwiftUI
import WhimsCore
import WhimsUI

/// A stand-in for the Today screen (WH-032): today's main whim from the bundled schedule, set in Allo.
struct TodayPlaceholderView: View {
    var day = WhimDay(now: .now)
    var schedule: Schedule = .bundled

    var body: some View {
        Text(schedule.dailyWhims(for: day).main.text)
            .font(Allo.font(.medium, size: 26, relativeTo: .title))
            .tracking(-0.52)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    TodayPlaceholderView()
}
