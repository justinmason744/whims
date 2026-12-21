import PhotosUI
import SwiftUI
import WhimsCore
import WhimsUI

/// After the hold: an optional photo, one line and a feeling. One job; who sees it is the next sheet.
struct NoteSheet: View {
    @Bindable var model: TodayModel
    let onClose: () -> Void
    @Environment(\.services) private var services
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// The watercolor has filled the screen and the composer is showing.
    @State private var open = false

    @State private var draft = NoteDraft()
    @State private var pickerItem: PhotosPickerItem?
    @State private var askingAudience = false
    @State private var customFeeling = false
    @FocusState private var lineFocused: Bool

    var body: some View {
        ZStack {
            WatercolorFill(filled: open, ramp: Palette.ramp(for: model.whim?.kind ?? .stranger))
            composer
                .opacity(open ? 1 : 0)
                .offset(y: open || reduceMotion ? 0 : 18)
        }
        .onAppear {
            withAnimation(.smooth(duration: reduceMotion ? 0.2 : 0.75)) { open = true }
        }
    }

    /// Fades the composer and drains the watercolor, then closes.
    private func dismiss() {
        lineFocused = false
        withAnimation(.smooth(duration: 0.45)) { open = false }
        Task {
            try? await Task.sleep(for: .seconds(0.45))
            onClose()
        }
    }

    private var composer: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Spacing.large) {
                if let whim = model.whim {
                    WhimRecap(whim: whim, feeling: draft.feeling, compact: lineFocused)
                }
                PhotoSlot(photo: draft.photo, compact: lineFocused, pickerItem: $pickerItem)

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
                    VStack(alignment: .leading, spacing: 6) {
                        Text("How did it make you feel?")
                            .whimsType(.bodyMedium)
                            .foregroundStyle(Palette.ink.opacity(0.5))
                        FeelingPicker(selection: $draft.feeling, kind: model.whim?.kind ?? .stranger) { customFeeling = true }
                    }
                    .transition(.opacity)
                }
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.top, Spacing.xSmall)
            .animation(.easeInOut(duration: 0.25), value: lineFocused)
            .navigationTitle("Add a note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .background(Color.clear)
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
        .containerBackground(.clear, for: .navigation)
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
                    try? await Task.sleep(for: .seconds(0.35))
                    dismiss()
                }
            }
            // Keep the painted composer as it is behind the sheet: no dimming.
            .presentationBackgroundInteraction(.enabled)
        }
        .sheet(isPresented: $customFeeling) {
            CustomFeelingSheet(kind: model.whim?.kind ?? .stranger) { feeling in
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

/// What you did, with its character wearing the feeling you pick. Comes to life once the sheet has settled.
private struct WhimRecap: View {
    let whim: Whim
    let feeling: Feeling?
    let compact: Bool

    var body: some View {
        HStack(spacing: Spacing.small) {
            Group {
                if let feeling {
                    CharacterView(kind: whim.kind, wearing: feeling)
                } else {
                    CharacterView(kind: whim.kind, mood: .done, reveal: true, revealDelay: 0.45)
                }
            }
            .frame(width: compact ? 44 : 64, height: compact ? 44 : 64)
            Text(whim.text)
                .whimsType(.bodyLarge)
                .fontWeight(.medium)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .animation(.easeInOut(duration: 0.25), value: compact)
        .accessibilityElement(children: .combine)
    }
}

/// The 1:1 photo slot. Empty, a soft tile that picks a photo.
private struct PhotoSlot: View {
    let photo: ImageRef?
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
                    Palette.ink.opacity(0.045)
                    VStack(spacing: Spacing.xSmall) {
                        Image(systemName: "camera")
                            .font(.system(size: compact ? 17 : 22))
                            .accessibilityHidden(true)
                        if !compact {
                            Text("Add a photo")
                                .whimsType(.bodyMedium)
                        }
                    }
                    .foregroundStyle(Palette.ink.opacity(0.6))
                }
            }
            .frame(width: compact ? 96 : nil, height: compact ? 96 : nil)
            .frame(maxWidth: compact ? nil : .infinity)
            .aspectRatio(1, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: Radius.large, style: .continuous))
        }
        .buttonStyle(.plain)
        .photosPicker(isPresented: $picking, selection: $pickerItem, matching: .images)
        .accessibilityLabel(photo == nil ? "Add a photo" : "Change photo")
        .animation(.easeInOut(duration: 0.25), value: compact)
    }
}

/// The six preset feelings, then "Something else" to make your own. Tapping the selected one clears it.
private struct FeelingPicker: View {
    @Binding var selection: Feeling?
    let kind: Kind
    let onCustom: () -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Spacing.xSmall) {
                ForEach(FeelingPreset.allCases, id: \.self) { preset in
                    let isOn = selection == .preset(preset)
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                            selection = isOn ? nil : .preset(preset)
                        }
                    } label: {
                        VStack(spacing: Spacing.xxSmall) {
                            CharacterView(kind: kind, feeling: preset, boils: isOn)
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
                Button(action: onCustom) {
                    VStack(spacing: Spacing.xxSmall) {
                        ZStack {
                            if case let .custom(custom) = selection {
                                CharacterView(kind: kind, wearing: .custom(custom), boils: false)
                            } else {
                                Circle()
                                    .fill(Palette.ink.opacity(0.06))
                                    .padding(6)
                                Image(systemName: "plus").font(.system(size: 15)).accessibilityHidden(true)
                            }
                        }
                        .frame(width: 52, height: 52)
                        Text(customName ?? "Something else")
                            .whimsType(.caption)
                            .lineLimit(1)
                    }
                    .frame(width: 66)
                    .opacity(isDimmed(custom: true) ? 0.4 : 1)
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
        // The row fades out at the trailing edge so the last feelings read as "more this way", not cut off.
        .mask(
            LinearGradient(stops: [
                .init(color: .black, location: 0), .init(color: .black, location: 0.86), .init(color: .clear, location: 1)
            ], startPoint: .leading, endPoint: .trailing)
        )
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
