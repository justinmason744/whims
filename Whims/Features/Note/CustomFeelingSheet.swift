import SwiftUI
import WhimsCore
import WhimsUI

/// Name your own feeling, then borrow a face and a paint from the presets.
struct CustomFeelingSheet: View {
    let onDone: (CustomFeeling) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var face: FeelingPreset = .giddy
    @State private var paint: FeelingPreset = .lucky
    @FocusState private var nameFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.xLarge) {
                    ZStack {
                        Circle()
                            .fill(Palette.ramp(for: paint).soft)
                            .frame(width: 84, height: 84)
                            .blur(radius: 10)
                        CharacterView(kind: .stranger, feeling: face)
                            .frame(width: 96, height: 96)
                    }
                    .animation(.easeInOut(duration: 0.25), value: paint)

                    TextField("Name it", text: $name)
                        .whimsType(.title2)
                        .multilineTextAlignment(.center)
                        .focused($nameFocused)
                        .padding(.vertical, Spacing.small)
                        .padding(.horizontal, Spacing.large)
                        .glassEffect(.regular, in: .capsule)
                        .frame(maxWidth: 240)

                    VStack(alignment: .leading, spacing: Spacing.small) {
                        Text("Face").whimsType(.bodyMedium).fontWeight(.medium)
                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: Spacing.small), count: 3),
                            spacing: Spacing.small
                        ) {
                            ForEach(FeelingPreset.allCases, id: \.self) { preset in
                                Button { face = preset } label: {
                                    CharacterView(kind: .stranger, feeling: preset, boils: false)
                                        .frame(height: 64)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, Spacing.xxSmall)
                                        .overlay {
                                            if face == preset {
                                                WobblyCircle(seed: 2, wobble: 0.05)
                                                    .stroke(Palette.ink, lineWidth: 2)
                                                    .frame(width: 76, height: 76)
                                            }
                                        }
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(preset.rawValue.capitalized + " face")
                                .accessibilityAddTraits(face == preset ? .isSelected : [])
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: Spacing.small) {
                        Text("Paint").whimsType(.bodyMedium).fontWeight(.medium)
                        HStack {
                            ForEach(FeelingPreset.allCases, id: \.self) { preset in
                                Button { paint = preset } label: {
                                    PaintDab(ramp: Palette.ramp(for: preset), selected: paint == preset)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(preset.rawValue.capitalized + " paint")
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                }
                .padding(Spacing.medium)
                .foregroundStyle(Palette.ink)
            }
            .navigationTitle("Your own feeling")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        if let feeling = CustomFeeling(name: name, face: face, paint: paint) {
                            onDone(feeling)
                            dismiss()
                        }
                    }
                    .buttonStyle(.glassProminent)
                    .foregroundStyle(.white)
                    .disabled(CustomFeeling(name: name, face: face, paint: paint) == nil)
                }
            }
        }
        .presentationDetents([.large])
        .sensoryFeedback(.selection, trigger: face)
        .sensoryFeedback(.selection, trigger: paint)
        .onAppear { nameFocused = true }
    }
}

/// A soft watercolor dab: off-register layers with a darker rim. Never a glossy sphere.
private struct PaintDab: View {
    let ramp: Ramp
    let selected: Bool

    var body: some View {
        ZStack {
            WobblyCircle(seed: 3, wobble: 0.07).fill(ramp.mid).frame(width: 34, height: 34)
            WobblyCircle(seed: 5, wobble: 0.09).fill(ramp.strong.opacity(0.55)).frame(width: 30, height: 28).offset(x: 2, y: -1)
            WobblyCircle(seed: 4, wobble: 0.07).stroke(ramp.deep.opacity(0.35), lineWidth: 1.5).frame(width: 34, height: 34)
        }
        .frame(width: 44, height: 44)
        .overlay {
            if selected {
                WobblyCircle(seed: 1).stroke(Palette.ink, lineWidth: 2).frame(width: 44, height: 44)
            }
        }
    }
}
