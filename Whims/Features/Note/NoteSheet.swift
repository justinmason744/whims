import PhotosUI
import SwiftUI
import WhimsCore
import WhimsUI

/// After the hold: an optional photo, one line and a feeling. One job; who sees it is the next sheet.
struct NoteSheet: View {
    @Bindable var model: TodayModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.services) private var services

    @State private var draft = NoteDraft()
    @State private var pickerItem: PhotosPickerItem?
    @State private var askingAudience = false
    @State private var customFeeling = false
    @FocusState private var lineFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Spacing.large) {
                PhotoSlot(
                    photo: draft.photo,
                    kind: model.whim?.kind ?? .stranger,
                    feeling: draft.feeling,
                    compact: lineFocused,
                    pickerItem: $pickerItem
                )

                TextField(model.whim?.linePrompt ?? "One line about it", text: $draft.line, axis: .vertical)
                    .whimsType(.title2)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1 ... 4)
                    .focused($lineFocused)
                    .submitLabel(.done)
                    .onChange(of: draft.line) { _, new in
                        if new.contains("\n") {
                            draft.line = new.replacingOccurrences(of: "\n", with: "")
                            lineFocused = false
                        }
                        if draft.line.count > NoteDraft.maxLineLength {
                            draft.line = String(draft.line.prefix(NoteDraft.maxLineLength))
                        }
                    }

                Spacer(minLength: 0)

                if !lineFocused {
                    FeelingPicker(selection: $draft.feeling) { customFeeling = true }
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.top, Spacing.xSmall)
            .animation(.easeInOut(duration: 0.25), value: lineFocused)
            .navigationTitle("Add a note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") { confirm() }
                        .buttonStyle(.glassProminent)
                        .foregroundStyle(.white)
                        .disabled(draft.isEmpty)
                }
            }
        }
        .presentationDragIndicator(.visible)
        .onAppear {
            if let note = model.today?.note { draft = NoteDraft(editing: note) }
        }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let ref = try? services.photos.save(data) {
                    draft.photo = ref
                }
            }
        }
        .sheet(isPresented: $askingAudience) {
            AudienceSheet { audience in
                Task {
                    await model.save(draft, choosing: audience)
                    askingAudience = false
                    dismiss()
                }
            }
        }
        .sheet(isPresented: $customFeeling) {
            CustomFeelingSheet { feeling in
                draft.feeling = .custom(feeling)
            }
        }
        .sensoryFeedback(.selection, trigger: draft.feeling)
    }

    private func confirm() {
        if draft.needsAudienceAsk(defaultAudience: model.defaultAudience) {
            lineFocused = false
            askingAudience = true
        } else {
            Task {
                await model.save(draft, choosing: nil)
                dismiss()
            }
        }
    }
}

/// The 1:1 photo slot. Empty, it picks a photo; with a photo, the character sits in the corner.
private struct PhotoSlot: View {
    let photo: ImageRef?
    let kind: Kind
    let feeling: Feeling?
    /// Smaller while typing, so the line stays above the keyboard.
    let compact: Bool
    @Binding var pickerItem: PhotosPickerItem?
    @State private var picking = false

    var body: some View {
        Button { picking = true } label: {
            ZStack {
                if let photo {
                    RefImage(ref: photo)
                } else {
                    RoundedRectangle(cornerRadius: Radius.large, style: .continuous)
                        .strokeBorder(Palette.ink.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                    if !compact {
                        VStack(spacing: Spacing.xSmall) {
                            Image(systemName: "camera")
                                .font(.system(size: 20))
                                .accessibilityHidden(true)
                            Text("Add a photo")
                                .whimsType(.bodyMedium)
                        }
                        .foregroundStyle(Palette.ink)
                    } else {
                        Image(systemName: "camera").foregroundStyle(Palette.ink).accessibilityHidden(true)
                    }
                }
            }
            .frame(width: compact ? 112 : nil, height: compact ? 112 : nil)
            .frame(maxWidth: compact ? nil : .infinity)
            .aspectRatio(1, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: Radius.large, style: .continuous))
            .overlay(alignment: .bottomTrailing) {
                CharacterView(kind: kind, mood: .done, feeling: feeling?.face)
                    .frame(width: compact ? 40 : 64, height: compact ? 40 : 64)
                    .offset(x: compact ? 10 : 8, y: compact ? 10 : 8)
            }
        }
        .buttonStyle(.plain)
        .photosPicker(isPresented: $picking, selection: $pickerItem, matching: .images)
        .accessibilityLabel(photo == nil ? "Add a photo" : "Change photo")
        .animation(.easeInOut(duration: 0.25), value: compact)
    }
}

/// "Your own" plus the six preset feelings. Tapping the selected one clears it.
private struct FeelingPicker: View {
    @Binding var selection: Feeling?
    let onCustom: () -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Spacing.xSmall) {
                Button(action: onCustom) {
                    VStack(spacing: Spacing.xxSmall) {
                        ZStack {
                            if case let .custom(custom) = selection {
                                CharacterView(kind: .stranger, feeling: custom.face, boils: false)
                            } else {
                                Circle()
                                    .strokeBorder(Palette.ink.opacity(0.7), style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
                                    .padding(8)
                                Image(systemName: "plus").font(.system(size: 15)).accessibilityHidden(true)
                            }
                        }
                        .frame(width: 52, height: 52)
                        Text(customName ?? "Your own")
                            .whimsType(.caption)
                            .lineLimit(1)
                    }
                    .frame(width: 66)
                    .opacity(isDimmed(custom: true) ? 0.4 : 1)
                }
                ForEach(FeelingPreset.allCases, id: \.self) { preset in
                    let isOn = selection == .preset(preset)
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                            selection = isOn ? nil : .preset(preset)
                        }
                    } label: {
                        VStack(spacing: Spacing.xxSmall) {
                            CharacterView(kind: .stranger, feeling: preset, boils: isOn)
                                .frame(width: 52, height: 52)
                                .scaleEffect(isOn ? 1.15 : 1)
                            Text(preset.rawValue.capitalized)
                                .whimsType(.caption)
                                .fontWeight(isOn ? .medium : .regular)
                        }
                        .frame(width: 66)
                        .opacity(isDimmed(preset: preset) ? 0.4 : 1)
                    }
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.vertical, Spacing.xSmall)
            .foregroundStyle(Palette.ink)
            .buttonStyle(.plain)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectStyle(.soft, for: .horizontal)
        .padding(.horizontal, -Spacing.medium)
        .contentMargins(.horizontal, Spacing.medium, for: .scrollContent)
        .padding(.bottom, Spacing.xSmall)
    }

    private var customName: String? {
        if case let .custom(custom) = selection { custom.name } else { nil }
    }

    private func isDimmed(preset: FeelingPreset? = nil, custom: Bool = false) -> Bool {
        guard let selection else { return false }
        if custom { if case .custom = selection { return false } else { return true } }
        return selection != .preset(preset!)
    }
}
