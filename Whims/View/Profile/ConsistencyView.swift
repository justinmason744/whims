import SwiftUI

struct ConsistencyView: View {
    @Environment(WhimStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private let trackerDays = 14

    private var completedDaySet: Set<Date> {
        let calendar = Calendar.current
        let days = store.completedWhims.map { calendar.startOfDay(for: $0.date) }
        return Set(days)
    }

    private var currentStreak: Int {
        let calendar = Calendar.current
        var streak = 0
        var day = calendar.startOfDay(for: Date())

        if !completedDaySet.contains(day),
           let yesterday = calendar.date(byAdding: .day, value: -1, to: day) {
            day = yesterday
        }

        while completedDaySet.contains(day) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }

        return streak
    }

    private var longestStreak: Int {
        let calendar = Calendar.current
        let sortedDays = completedDaySet.sorted()
        guard !sortedDays.isEmpty else { return 0 }

        var best = 1
        var running = 1

        for index in 1..<sortedDays.count {
            let previous = sortedDays[index - 1]
            let day = sortedDays[index]
            if let expectedNext = calendar.date(byAdding: .day, value: 1, to: previous),
               calendar.isDate(day, inSameDayAs: expectedNext) {
                running += 1
                best = max(best, running)
            } else {
                running = 1
            }
        }

        return best
    }

    private var thisMonthCompleted: Int {
        let calendar = Calendar.current
        let now = Date()
        return completedDaySet.filter { calendar.isDate($0, equalTo: now, toGranularity: .month) }.count
    }

    private var totalCompleted: Int {
        store.completedWhims.count
    }

    private var recentDays: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<trackerDays).compactMap { offset in
            calendar.date(byAdding: .day, value: -(trackerDays - 1 - offset), to: today)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                topBar

                VStack(alignment: .leading, spacing: 8) {
                    Text("Consistency")
                        .font(.instrumentSerifItalic(34))
                        .foregroundStyle(Color.whimNearBlack)
                    Text("A gentle look at the rhythm you’ve built.")
                        .instrumentSansFont(14)
                        .foregroundStyle(Color.whimNearBlack.opacity(0.62))
                }

                currentStreakCard
                statsGrid
                recentConsistencyCard

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whimBlueBg.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Color.whimNearBlack)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)

            Spacer()
        }
    }

    private var currentStreakCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Current streak")
                .instrumentSansMediumFont(14)
                .foregroundStyle(Color.whimNearBlack.opacity(0.62))

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(currentStreak)")
                    .font(.instrumentSerifItalic(46))
                    .foregroundStyle(Color.whimNearBlack)
                Text(currentStreak == 1 ? "day" : "days")
                    .instrumentSansFont(16)
                    .foregroundStyle(Color.whimNearBlack.opacity(0.72))
            }

            Text(currentStreak > 0 ? "Small steps, steady rhythm." : "Start a new rhythm today.")
                .instrumentSansFont(14)
                .foregroundStyle(Color.whimNearBlack.opacity(0.68))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        )
    }

    private var statsGrid: some View {
        HStack(spacing: 10) {
            statCard(title: "Longest", value: "\(longestStreak)", subtitle: longestStreak == 1 ? "day" : "days")
            statCard(title: "Completed", value: "\(totalCompleted)", subtitle: "all time")
            statCard(title: "This month", value: "\(thisMonthCompleted)", subtitle: "days")
        }
    }

    private func statCard(title: String, value: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .instrumentSansFont(12)
                .foregroundStyle(Color.whimNearBlack.opacity(0.56))
            Text(value)
                .font(.instrumentSerif(28))
                .foregroundStyle(Color.whimNearBlack)
            Text(subtitle)
                .instrumentSansFont(12)
                .foregroundStyle(Color.whimNearBlack.opacity(0.56))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 1)
        )
    }

    private var recentConsistencyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last 14 days")
                .instrumentSansMediumFont(14)
                .foregroundStyle(Color.whimNearBlack.opacity(0.7))

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
                ForEach(recentDays, id: \.self) { day in
                    RoundedRectangle(cornerRadius: 5)
                        .fill(completedDaySet.contains(day) ? Color.whimGreen.opacity(0.86) : Color.whimNearBlack.opacity(0.12))
                        .frame(height: 16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .stroke(Color.whimNearBlack.opacity(0.08), lineWidth: completedDaySet.contains(day) ? 0 : 1)
                        )
                        .accessibilityLabel(completedDaySet.contains(day) ? "Completed day" : "No completion")
                }
            }

            Text("Filled marks show days you completed a whim.")
                .instrumentSansFont(12)
                .foregroundStyle(Color.whimNearBlack.opacity(0.55))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.05), radius: 7, y: 2)
        )
    }
}

#Preview {
    NavigationStack {
        ConsistencyView()
            .environment(WhimStore())
    }
}
