//
//  WhimCalendarView.swift
//  Whims
//
//  Created by Justin Mason on 3/25/26.
//


import SwiftUI

struct WhimCalendarView: View {
    @Environment(WhimStore.self) private var store
    @State private var selectedMonth = Date.now

    private let calendar = Calendar.current
    private let daysOfWeek = ["S", "M", "T", "W", "T", "F", "S"]

    var body: some View {
        VStack(spacing: 16) {
            // Month navigation
            HStack {
                Button {
                    selectedMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(Color.whimNearBlack)
                }

                Spacer()

                Text(selectedMonth.formatted(.dateTime.month(.wide).year()))
                    .instrumentSansMediumFont(16)
                    .foregroundStyle(Color.whimNearBlack)

                Spacer()

                Button {
                    selectedMonth = calendar.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                } label: {
                    Image(systemName: "chevron.right")
                        .foregroundStyle(Color.whimNearBlack)
                }
            }
            .padding(.horizontal, 24)

            // Day of week headers
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .instrumentSansFont(12)
                        .foregroundStyle(Color.whimNearBlack.opacity(0.4))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 16)

            // Day grid
            let days = daysInMonth()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(days, id: \.self) { date in
                    if let date {
                        let hasWhim = store.completedWhims.contains {
                            calendar.isDate($0.date, inSameDayAs: date)
                        }
                        let isToday = calendar.isDateInToday(date)

                        Text("\(calendar.component(.day, from: date))")
                            .instrumentSansFont(14)
                            .foregroundStyle(isToday ? .white : Color.whimNearBlack)
                            .frame(width: 36, height: 36)
                            .background(
                                Circle()
                                    .fill(isToday ? Color.whimGreen : hasWhim ? Color.whimGreen.opacity(0.15) : .clear)
                            )
                    } else {
                        Text("")
                            .frame(width: 36, height: 36)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func daysInMonth() -> [Date?] {
        let components = calendar.dateComponents([.year, .month], from: selectedMonth)
        guard let firstOfMonth = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: firstOfMonth) else {
            return []
        }

        let firstWeekday = calendar.component(.weekday, from: firstOfMonth) - 1
        var days: [Date?] = Array(repeating: nil, count: firstWeekday)

        for day in range {
            var dayComponents = components
            dayComponents.day = day
            days.append(calendar.date(from: dayComponents))
        }

        return days
    }
}
