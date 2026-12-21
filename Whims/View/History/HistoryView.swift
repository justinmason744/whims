import SwiftUI

struct HistoryView: View {
    enum ViewMode {
        case carousel
        case list
    }

    private struct MonthSection: Identifiable {
        let monthStart: Date
        let items: [CompletedWhim]
        var id: Date { monthStart }
    }

    @Environment(WhimStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var centeredId: UUID?
    @State private var viewMode: ViewMode = .carousel
    @State private var cardDistances: [UUID: CGFloat] = [:]
    @State private var selectedListWhim: CompletedWhim?

    private var sortedWhims: [CompletedWhim] {
        store.completedWhims.sorted { $0.date < $1.date }
    }

    private var reverseSortedWhims: [CompletedWhim] {
        store.completedWhims.sorted { $0.date > $1.date }
    }

    private var listSections: [MonthSection] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: reverseSortedWhims) { whim in
            calendar.date(from: calendar.dateComponents([.year, .month], from: whim.date)) ?? whim.date
        }

        return grouped
            .map { MonthSection(monthStart: $0.key, items: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.monthStart > $1.monthStart }
    }

    private var isCompletedToday: Bool {
        let calendar = Calendar.current
        return store.completedWhims.contains { calendar.isDateInToday($0.date) }
    }

    @ViewBuilder
    private var pageBackground: some View {
        if isCompletedToday {
            LinearGradient(
                colors: [Color(hex: "0E5D85"), Color(hex: "024A6D")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        } else {
            Color.whimBlueBg.ignoresSafeArea()
        }
    }

    var body: some View {
        GeometryReader { screen in
            let safeScreenWidth = max(screen.size.width, 1)
            let cardWidth = max(safeScreenWidth - 64, 0)
            let hPad = max((safeScreenWidth - cardWidth) / 2, 0)
            let screenMidX = screen.frame(in: .global).midX

            ZStack {
                VStack(spacing: 0) {
                    headerBar

                    if store.completedWhims.isEmpty {
                        emptyState
                    } else if viewMode == .carousel {
                        Spacer(minLength: 12)

                        GeometryReader { carouselGeo in
                            let indicatorHeight: CGFloat = sortedWhims.count > 1 ? 34 : 0
                            let cardHeight = max(carouselGeo.size.height - indicatorHeight, 0)

                            VStack(spacing: 0) {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 14) {
                                        ForEach(sortedWhims) { completed in
                                            GeometryReader { cardGeo in
                                                let offset = cardGeo.frame(in: .global).midX - screenMidX
                                                let normalized = offset / safeScreenWidth
                                                let rotation = normalized * 14.0
                                                let distance = abs(normalized)
                                                let clampedDistance = min(distance, 1.0)
                                                let scale = max(1.0 - clampedDistance * 0.06, 0.94)
                                                let opacity = max(1.0 - clampedDistance * 0.12, 0.88)

                                            WhimCard(
                                                completed: completed,
                                                dateTextColor: isCompletedToday ? Color.white.opacity(0.95) : Color.whimNearBlack
                                            )
                                                .rotation3DEffect(
                                                    .degrees(rotation),
                                                    axis: (x: 0, y: 1, z: 0),
                                                    perspective: 0.35
                                                )
                                                    .scaleEffect(scale)
                                                    .opacity(opacity)
                                                    .preference(
                                                        key: CarouselDistancePreferenceKey.self,
                                                        value: [completed.id: clampedDistance]
                                                    )
                                            }
                                            .frame(width: cardWidth, height: cardHeight)
                                            .id(completed.id)
                                        }
                                    }
                                    .scrollTargetLayout()
                                    .padding(.horizontal, hPad)
                                }
                                .scrollTargetBehavior(.viewAligned)
                                .scrollPosition(id: $centeredId)
                                .defaultScrollAnchor(.trailing)
                                .frame(maxWidth: .infinity)
                                .frame(height: cardHeight)
                                .onAppear {
                                    centeredId = sortedWhims.last?.id
                                }

                                if sortedWhims.count > 1 {
                                    PaginationDots(
                                        totalIDs: sortedWhims.map(\.id),
                                        distances: cardDistances,
                                        fallbackCurrentID: centeredId ?? sortedWhims.last?.id,
                                        tint: isCompletedToday ? Color.white : Color.whimNearBlack
                                    )
                                    .frame(height: indicatorHeight)
                                    .padding(.top, 4)
                                }
                            }
                        }
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                                ForEach(listSections) { section in
                                    Section {
                                        VStack(spacing: 0) {
                                            ForEach(Array(section.items.enumerated()), id: \.element.id) { index, completed in
                                                listRow(completed: completed, isLast: index == section.items.count - 1)
                                                    .padding(.horizontal, 20)
                                                    .padding(.bottom, 12)
                                            }
                                        }
                                        .padding(.top, 8)
                                    } header: {
                                        monthHeader(section.monthStart)
                                    }
                                }
                            }
                            .padding(.top, 6)
                            .padding(.bottom, 70)
                        }
                    }
                }

                if let selectedListWhim {
                    listOverlay(for: selectedListWhim, in: screen.size)
                        .transition(.opacity)
                        .zIndex(20)
                }
            }
        }
        .background(pageBackground)
        .onChange(of: store.completedWhims.count) {
            centeredId = sortedWhims.last?.id
        }
        .onChange(of: store.completedWhims) {
            guard let selectedID = selectedListWhim?.id else { return }
            selectedListWhim = store.completedWhims.first(where: { $0.id == selectedID })
        }
        .onPreferenceChange(CarouselDistancePreferenceKey.self) { value in
            cardDistances = value
        }
    }

    private var headerBar: some View {
        HStack {
            Text("Past Whims")
                .font(.instrumentSerifItalic(28))
                .foregroundStyle(isCompletedToday ? Color.white.opacity(0.95) : Color.whimNearBlack)

            Spacer()

            HStack(spacing: 8) {
                modeButton(icon: "rectangle.stack", mode: .carousel)
                modeButton(icon: "list.bullet", mode: .list)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private func modeButton(icon: String, mode: ViewMode) -> some View {
        let selected = viewMode == mode
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewMode = mode
            }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(selected ? Color.white : Color.whimNearBlack.opacity(0.65))
                .frame(width: 34, height: 34)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(selected ? Color.whimNearBlack.opacity(isCompletedToday ? 0.35 : 0.8) : Color.whimPaper.opacity(0.7))
                )
        }
        .buttonStyle(.plain)
    }

    private func monthHeader(_ date: Date) -> some View {
        Text(monthText(for: date))
            .instrumentSansMediumFont(12)
            .textCase(.uppercase)
            .tracking(1.2)
            .foregroundStyle(isCompletedToday ? Color.white.opacity(0.72) : Color.whimNearBlack.opacity(0.52))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(isCompletedToday ? Color.clear : Color.whimBlueBg)
    }

    private func listRow(completed: CompletedWhim, isLast: Bool) -> some View {
        let whim = WhimProvider.allWhims.first(where: { $0.id == completed.whimId })
        let emoji = completed.reactionEmoji ?? completed.feeling?.emoji ?? "✓"

        return Button {
            Haptics.impact(.light)
            if reduceMotion {
                selectedListWhim = completed
            } else {
                withAnimation(.easeOut(duration: 0.2)) {
                    selectedListWhim = completed
                }
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(spacing: 0) {
                    Text(dayText(for: completed.date))
                        .instrumentSansMediumFont(12)
                        .foregroundStyle(isCompletedToday ? Color.white.opacity(0.85) : Color.whimNearBlack.opacity(0.75))
                        .frame(height: 20)

                    ZStack {
                        Circle()
                            .fill(Color.whimPaper)
                            .overlay(Circle().stroke(Color.whimNearBlack.opacity(0.16), lineWidth: 1.2))
                            .frame(width: 28, height: 28)
                        Text(emoji)
                            .font(.system(size: 14))
                    }
                    .padding(.top, 4)

                    if !isLast {
                        Rectangle()
                            .fill((isCompletedToday ? Color.white : Color.whimNearBlack).opacity(0.24))
                            .frame(width: 1.5)
                            .frame(maxHeight: .infinity)
                            .padding(.top, 6)
                    }
                }
                .frame(width: 36, alignment: .top)

                HStack(alignment: .top, spacing: 12) {
                    listVisual(for: completed, whim: whim)

                    VStack(alignment: .leading, spacing: 7) {
                        Text(whim?.text ?? "Whim")
                            .font(.instrumentSerif(20))
                            .foregroundStyle(Color.whimNearBlack)
                            .fixedSize(horizontal: false, vertical: true)

                        if let note = completed.note, !note.isEmpty {
                            Text(note)
                                .instrumentSansFont(13)
                                .foregroundStyle(Color.whimNearBlack.opacity(0.6))
                                .lineLimit(2)
                        }

                        Text(fullDateText(for: completed.date))
                            .instrumentSansFont(12)
                            .foregroundStyle(Color.whimNearBlack.opacity(0.42))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.whimPaper)
                        .shadow(color: .black.opacity(0.07), radius: 8, y: 2)
                )
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func listVisual(for completed: CompletedWhim, whim: Whim?) -> some View {
        if case .photo(let filename) = completed.media,
           let image = loadWhimImage(filename: filename) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 96, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        } else if let whim {
            Image(whim.illustration)
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func listOverlay(for completed: CompletedWhim, in size: CGSize) -> some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissListOverlay()
                }

            VStack(alignment: .trailing, spacing: 8) {
                Button {
                    Haptics.impact(.light)
                    if let updated = store.toggleFavorite(for: completed.id) {
                        selectedListWhim = updated
                    }
                } label: {
                    Image(systemName: completed.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(completed.isFavorite ? Color(red: 0.78, green: 0.21, blue: 0.27) : Color.whimNearBlack.opacity(0.78))
                        .frame(width: 40, height: 40)
                        .background(
                            Circle()
                                .fill(Color.whimPaper.opacity(0.94))
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(completed.isFavorite ? "Remove from favorites" : "Add to favorites")

                WhimCard(completed: completed)
                    .frame(width: min(size.width - 24, 360), height: min(size.height * 0.78, 680))
                    .scaleEffect(1)
                    .onTapGesture { }
            }
        }
    }

    private func dismissListOverlay() {
        if reduceMotion {
            selectedListWhim = nil
        } else {
            withAnimation(.easeOut(duration: 0.2)) {
                selectedListWhim = nil
            }
        }
    }

    private var emptyState: some View {
        VStack {
            Spacer()
            VStack(spacing: 12) {
                Text("No whims yet")
                    .font(.instrumentSerifItalic(22))
                    .foregroundStyle(isCompletedToday ? Color.white.opacity(0.92) : Color.whimNearBlack)
                Text("Complete and reflect on your first whim to see it here.")
                    .instrumentSansFont(14)
                    .foregroundStyle(isCompletedToday ? Color.white.opacity(0.7) : Color.whimNearBlack.opacity(0.5))
                    .multilineTextAlignment(.center)
            }
            Spacer()
        }
    }

    private func monthText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }

    private func fullDateText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }

    private func dayText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
}

private struct CarouselDistancePreferenceKey: PreferenceKey {
    static var defaultValue: [UUID: CGFloat] = [:]

    static func reduce(value: inout [UUID: CGFloat], nextValue: () -> [UUID: CGFloat]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private struct PaginationDots: View {
    let totalIDs: [UUID]
    let distances: [UUID: CGFloat]
    let fallbackCurrentID: UUID?
    let tint: Color

    private var activeID: UUID? {
        if let nearest = distances.min(by: { $0.value < $1.value })?.key {
            return nearest
        }
        return fallbackCurrentID
    }

    private var activeIndex: Int {
        guard let activeID,
              let index = totalIDs.firstIndex(of: activeID) else {
            return max(totalIDs.count - 1, 0)
        }
        return index
    }

    private var visibleIndices: [Int] {
        if totalIDs.count <= 7 { return Array(0..<totalIDs.count) }
        let lower = max(activeIndex - 3, 0)
        let upper = min(lower + 6, totalIDs.count - 1)
        let adjustedLower = max(upper - 6, 0)
        return Array(adjustedLower...upper)
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(visibleIndices, id: \.self) { index in
                let id = totalIDs[index]
                let fallbackDistance = CGFloat(abs(index - activeIndex)) * 0.35
                let distance = min(distances[id] ?? fallbackDistance, 1.2)
                let width = max(4.5, 12 - distance * 6.2)
                let height = max(2.5, 5 - distance * 2.2)
                let opacity = max(0.14, 0.62 - distance * 0.28)

                Capsule()
                    .fill(tint.opacity(opacity))
                    .frame(width: width, height: height)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.easeOut(duration: 0.18), value: distances)
        .animation(.easeOut(duration: 0.18), value: fallbackCurrentID)
    }
}
