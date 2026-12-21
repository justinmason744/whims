import SwiftUI

struct FilterSheet: View {
    let baseWhims: [CompletedWhim]
    @Binding var selectedWhimIds: Set<String>
    @Binding var selectedFeelings: Set<Feeling>

    @Environment(\.dismiss) private var dismiss

    private var availableWhims: [Whim] {
        let ids = Set(baseWhims.map(\.whimId))
        return WhimProvider.allWhims
            .filter { ids.contains($0.id) }
            .sorted { $0.text < $1.text }
    }

    private var matchingCount: Int {
        baseWhims.filter { whim in
            let whimPass = selectedWhimIds.isEmpty || selectedWhimIds.contains(whim.whimId)
            let feelingPass = selectedFeelings.isEmpty || (whim.feeling.map { selectedFeelings.contains($0) } ?? false)
            return whimPass && feelingPass
        }.count
    }

    private var hasActiveFilters: Bool {
        !selectedWhimIds.isEmpty || !selectedFeelings.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Whim")
                        .instrumentSansMediumFont(13)
                        .textCase(.uppercase)
                        .tracking(1.3)
                        .foregroundStyle(Color.whimNearBlack.opacity(0.52))

                    chipWrap(items: availableWhims.map { ($0.id, $0.text) }, selection: $selectedWhimIds)

                    Text("Feeling")
                        .instrumentSansMediumFont(13)
                        .textCase(.uppercase)
                        .tracking(1.3)
                        .foregroundStyle(Color.whimNearBlack.opacity(0.52))
                        .padding(.top, 6)

                    chipWrap(items: Feeling.all.map { ($0.rawValue, $0.emoji + " " + $0.label) }, selection: Binding(
                        get: { Set(selectedFeelings.map(\.rawValue)) },
                        set: { newValues in
                            selectedFeelings = Set(newValues.compactMap(Feeling.init(rawValue:)))
                        }
                    ))
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 28)
            }
            .background(Color.whimBlueBg.ignoresSafeArea())
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Reset") {
                        selectedWhimIds.removeAll()
                        selectedFeelings.removeAll()
                    }
                    .disabled(!hasActiveFilters)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    dismiss()
                } label: {
                    Text("Show \(matchingCount) whim\(matchingCount == 1 ? "" : "s")")
                        .instrumentSansMediumFont(16)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Capsule().fill(Color.whimNearBlack))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                }
                .background(Color.whimBlueBg)
            }
        }
        .presentationDetents([.large])
    }

    private func chipWrap(items: [(id: String, label: String)], selection: Binding<Set<String>>) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 10)], alignment: .leading, spacing: 10) {
            ForEach(items, id: \.id) { item in
                let isSelected = selection.wrappedValue.contains(item.id)
                Button {
                    var values = selection.wrappedValue
                    if isSelected {
                        values.remove(item.id)
                    } else {
                        values.insert(item.id)
                    }
                    selection.wrappedValue = values
                } label: {
                    Text(item.label)
                        .instrumentSansFont(14)
                        .foregroundStyle(isSelected ? Color.white : Color.whimNearBlack)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(isSelected ? Color.whimNearBlack : Color.white.opacity(0.8))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.whimNearBlack.opacity(isSelected ? 0 : 0.14), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}
