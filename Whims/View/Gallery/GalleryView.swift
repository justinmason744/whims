import SwiftUI

struct GalleryView: View {
    enum QuickFilter {
        case all
        case withPhotos
    }

    private struct MonthSection: Identifiable {
        let monthStart: Date
        let items: [CompletedWhim]

        var id: Date { monthStart }
    }

    @Environment(WhimStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let initialTargetCompletedWhimID: UUID?

    @Namespace private var galleryNamespace
    @State private var quickFilter: QuickFilter = .all
    @State private var selectedWhimIds: Set<String> = []
    @State private var selectedFeelings: Set<Feeling> = []
    @State private var showFilterSheet = false
    @State private var hasAppliedInitialTarget = false
    @State private var highlightedCompletedWhimID: UUID?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(initialTargetCompletedWhimID: UUID? = nil) {
        self.initialTargetCompletedWhimID = initialTargetCompletedWhimID
    }

    private var sortedWhims: [CompletedWhim] {
        store.completedWhims.sorted { $0.date > $1.date }
    }

    private var quickFilteredWhims: [CompletedWhim] {
        sortedWhims.filter { whim in
            switch quickFilter {
            case .all:
                return true
            case .withPhotos:
                if case .photo = whim.media {
                    return true
                }
                return false
            }
        }
    }

    private var filteredWhims: [CompletedWhim] {
        quickFilteredWhims.filter { whim in
            let whimPass = selectedWhimIds.isEmpty || selectedWhimIds.contains(whim.whimId)
            let feelingPass = selectedFeelings.isEmpty || (whim.feeling.map { selectedFeelings.contains($0) } ?? false)
            return whimPass && feelingPass
        }
    }

    private var monthSections: [MonthSection] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredWhims) { whim in
            calendar.date(from: calendar.dateComponents([.year, .month], from: whim.date)) ?? whim.date
        }

        return grouped
            .map { start, whims in
                MonthSection(monthStart: start, items: whims.sorted { $0.date > $1.date })
            }
            .sorted { $0.monthStart > $1.monthStart }
    }

    private var hasAdvancedFilters: Bool {
        !selectedWhimIds.isEmpty || !selectedFeelings.isEmpty
    }

    private var hasAnyFilters: Bool {
        quickFilter == .withPhotos || hasAdvancedFilters
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar

            if store.completedWhims.isEmpty {
                emptyState
            } else if filteredWhims.isEmpty {
                filteredEmptyState
            } else {
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                            ForEach(monthSections) { section in
                                Section {
                                    VStack(spacing: 0) {
                                        ForEach(Array(section.items.enumerated()), id: \.element.id) { index, completed in
                                            timelineRow(completed: completed, isLastInSection: index == section.items.count - 1)
                                                .padding(.horizontal, 20)
                                                .padding(.bottom, 12)
                                                .id(completed.id)
                                        }
                                    }
                                    .padding(.top, 8)
                                } header: {
                                    monthHeader(section.monthStart)
                                }
                            }
                        }
                        .padding(.top, 6)
                        .padding(.bottom, 60)
                    }
                    .onAppear {
                        applyInitialTargetIfNeeded(using: proxy)
                    }
                    .onChange(of: filteredWhims.count) {
                        applyInitialTargetIfNeeded(using: proxy)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whimBlueBg.ignoresSafeArea())
        .navigationBarHidden(true)
        .navigationDestination(for: CompletedWhim.self) { completed in
            if #available(iOS 18.0, *) {
                WhimDetailView(completed: completed)
                    .navigationTransition(.zoom(sourceID: completed.id, in: galleryNamespace))
            } else {
                WhimDetailView(completed: completed)
            }
        }
        .sheet(isPresented: $showFilterSheet) {
            FilterSheet(
                baseWhims: quickFilteredWhims,
                selectedWhimIds: $selectedWhimIds,
                selectedFeelings: $selectedFeelings
            )
        }
    }

    private var topBar: some View {
        VStack(spacing: 10) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.whimNearBlack)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Back")

                Spacer()

                Text("Gallery")
                    .font(.instrumentSerifItalic(28))
                    .foregroundStyle(Color.whimNearBlack)

                Spacer()

                Color.clear
                    .frame(width: 20, height: 20)
            }
            .frame(height: 44)
            .padding(.horizontal, 24)

            HStack(spacing: 8) {
                quickFilterPill(title: "All", isSelected: quickFilter == .all) {
                    quickFilter = .all
                }

                quickFilterPill(title: "With photos", isSelected: quickFilter == .withPhotos) {
                    quickFilter = .withPhotos
                }

                Spacer(minLength: 0)

                Button {
                    showFilterSheet = true
                } label: {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.whimNearBlack)
                        .frame(width: 36, height: 36)
                        .background(
                            Circle()
                                .fill(Color.whimPaper)
                        )
                        .overlay(alignment: .topTrailing) {
                            if hasAdvancedFilters {
                                Circle()
                                    .fill(Color.whimGreen)
                                    .frame(width: 9, height: 9)
                                    .offset(x: 3, y: -3)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("More filters")
                .accessibilityHint("Opens advanced gallery filters")
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 4)
        .padding(.bottom, 10)
    }

    private func quickFilterPill(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .instrumentSansMediumFont(13)
                .foregroundStyle(isSelected ? Color.white : Color.whimNearBlack)
                .padding(.horizontal, 14)
                .frame(height: 32)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.whimNearBlack : Color.whimPaper)
                )
                .overlay(
                    Capsule()
                        .stroke(Color.whimNearBlack.opacity(isSelected ? 0 : 0.12), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func monthHeader(_ date: Date) -> some View {
        Text(monthText(for: date))
            .instrumentSansMediumFont(12)
            .textCase(.uppercase)
            .tracking(1.4)
            .foregroundStyle(Color.whimNearBlack.opacity(0.52))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.whimBlueBg)
    }

    private func timelineRow(completed: CompletedWhim, isLastInSection: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(Color.whimPaper)
                        .overlay(Circle().stroke(Color.whimNearBlack.opacity(0.16), lineWidth: 1.5))
                        .frame(width: 32, height: 32)

                    Text(completed.reactionEmoji ?? completed.feeling?.emoji ?? "✓")
                        .font(.system(size: 15))
                }

                if !isLastInSection {
                    DashedLine()
                        .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [2, 4]))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.2))
                        .frame(maxWidth: 1, maxHeight: .infinity)
                        .padding(.vertical, 4)
                }
            }
            .frame(width: 40, alignment: .top)

            timelineLink(for: completed)
                .padding(.bottom, isLastInSection ? 0 : 2)
        }
    }

    @ViewBuilder
    private func timelineLink(for completed: CompletedWhim) -> some View {
        if #available(iOS 18.0, *) {
            NavigationLink(value: completed) {
                TimelineCell(
                    completed: completed,
                    isHighlighted: highlightedCompletedWhimID == completed.id
                )
                    .matchedTransitionSource(id: completed.id, in: galleryNamespace)
            }
            .buttonStyle(.plain)
        } else {
            NavigationLink(value: completed) {
                TimelineCell(
                    completed: completed,
                    isHighlighted: highlightedCompletedWhimID == completed.id
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func applyInitialTargetIfNeeded(using proxy: ScrollViewProxy) {
        guard !hasAppliedInitialTarget else { return }
        defer { hasAppliedInitialTarget = true }

        guard let targetID = initialTargetCompletedWhimID,
              filteredWhims.contains(where: { $0.id == targetID }) else {
            return
        }

        DispatchQueue.main.async {
            if reduceMotion {
                proxy.scrollTo(targetID, anchor: .center)
            } else {
                withAnimation(.easeInOut(duration: 0.32)) {
                    proxy.scrollTo(targetID, anchor: .center)
                }
            }
            highlightedCompletedWhimID = targetID
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.25) {
                if reduceMotion {
                    highlightedCompletedWhimID = nil
                } else {
                    withAnimation(.easeOut(duration: 0.35)) {
                        highlightedCompletedWhimID = nil
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Text("No whims yet")
                .font(.instrumentSerifItalic(24))
                .foregroundStyle(Color.whimNearBlack)
            Text("Complete your first whim to start your gallery.")
                .instrumentSansFont(14)
                .foregroundStyle(Color.whimNearBlack.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Spacer()
        }
    }

    private var filteredEmptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Text("No matches")
                .font(.instrumentSerifItalic(24))
                .foregroundStyle(Color.whimNearBlack)
            Text(hasAnyFilters ? "Try removing one or more filters." : "No items found.")
                .instrumentSansFont(14)
                .foregroundStyle(Color.whimNearBlack.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            Button("Clear filters") {
                quickFilter = .all
                selectedWhimIds.removeAll()
                selectedFeelings.removeAll()
            }
            .instrumentSansMediumFont(14)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 16)
            .frame(height: 36)
            .background(Capsule().fill(Color.whimNearBlack))
            .buttonStyle(.plain)

            Spacer()
        }
    }

    private func monthText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}

private struct DashedLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        return path
    }
}

#Preview("Gallery - Empty") {
    NavigationStack {
        GalleryView()
            .environment(WhimStore.previewEmpty)
    }
}

#Preview("Gallery - Targeted") {
    NavigationStack {
        GalleryView(initialTargetCompletedWhimID: WhimStore.previewWithSampleData.completedWhims.last?.id)
            .environment(WhimStore.previewWithSampleData)
    }
    .environment(\.dynamicTypeSize, .accessibility2)
}

private extension WhimStore {
    static var previewEmpty: WhimStore {
        let store = WhimStore()
        store.completedWhims = []
        return store
    }

    static var previewWithSampleData: WhimStore {
        let store = WhimStore()
        let now = Date()
        store.completedWhims = [
            CompletedWhim(
                id: UUID(),
                whimId: "1",
                date: now.addingTimeInterval(-86_400 * 3),
                feeling: .good,
                reactionEmoji: "🙂",
                note: "Felt grounding.",
                media: nil
            ),
            CompletedWhim(
                id: UUID(),
                whimId: "2",
                date: now.addingTimeInterval(-86_400 * 1),
                feeling: .grateful,
                reactionEmoji: "🙏",
                note: "Called someone I miss.",
                media: .photo(filename: "missing_preview.jpg")
            )
        ]
        return store
    }
}
