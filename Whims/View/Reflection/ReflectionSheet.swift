import SwiftUI
import PhotosUI

struct ReflectionSheet: View {
    private struct ReactionOption: Hashable {
        let emoji: String
        let label: String
        let feeling: Feeling?
    }

    @Environment(WhimStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let whim: Whim
    @Binding var didSave: Bool
    @Binding var savedCompletedWhimID: UUID?

    @State private var selectedReactionEmoji: String?
    @State private var note: String = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoImage: Image?
    @State private var capturedPhoto: UIImage?
    @State private var showPhotoPicker = false

    @FocusState private var isNoteFocused: Bool

    private var reactionOptions: [ReactionOption] {
        [
            ReactionOption(emoji: "🙂", label: "Good.", feeling: .good),
            ReactionOption(emoji: "😁", label: "Great.", feeling: .great),
            ReactionOption(emoji: "😌", label: "Calm.", feeling: .calm),
            ReactionOption(emoji: "🙏", label: "Grateful.", feeling: .grateful),
            ReactionOption(emoji: "⚡", label: "Hyped.", feeling: .hype),
            ReactionOption(emoji: "🌟", label: "Hopeful.", feeling: .hopeful),
            ReactionOption(emoji: "❤️", label: "Loved.", feeling: nil)
        ]
    }

    private var selectedReaction: ReactionOption? {
        guard let selectedReactionEmoji else { return nil }
        return reactionOptions.first(where: { $0.emoji == selectedReactionEmoji })
    }

    private var trimmedNote: String {
        note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isSaveEnabled: Bool {
        !trimmedNote.isEmpty
    }

    private var notesHelperText: String {
        "What happened? How did it feel? What stands out?"
    }

    var body: some View {
        GeometryReader { _ in
            ZStack {
                Color.white.ignoresSafeArea()

                VStack(spacing: 0) {
                    topChrome

                    VStack(alignment: .leading, spacing: 12) {
                        whimHeaderCard
                        reactionSection
                        noteSection
                        photoSection
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 110)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .bottom) {
                    bottomActionBar
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                isNoteFocused = false
            }
        }
        .photosPicker(isPresented: $showPhotoPicker, selection: $selectedPhoto, matching: .images)
        .onChange(of: selectedPhoto) {
            Task {
                if let data = try? await selectedPhoto?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    photoImage = Image(uiImage: uiImage)
                    capturedPhoto = uiImage
                }
            }
        }
    }

    private var topChrome: some View {
        VStack(spacing: 6) {
            Capsule()
                .fill(Color.whimNearBlack.opacity(0.18))
                .frame(width: 36, height: 5)
                .padding(.top, 8)

            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.6))
                        .frame(width: 42, height: 42)
                        .background(
                            Circle()
                                .fill(Color.white.opacity(0.95))
                                .overlay(
                                    Circle()
                                        .stroke(Color.whimNearBlack.opacity(0.1), lineWidth: 1)
                                )
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
        }
    }

    private var whimHeaderCard: some View {
        WhimPaperCard(text: whim.text, fontSize: 26, alignment: .leading)
    }

    private var reactionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text("It made me feel…")
                    .font(.instrumentSerifItalic(16))
                    .foregroundStyle(Color.whimNearBlack.opacity(0.75))

                if let selectedReaction {
                    Text(selectedReaction.label)
                        .font(.instrumentSerif(16))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.9))
                }

                Spacer(minLength: 0)
            }

            LazyVGrid(columns: [GridItem(.fixed(56), spacing: 12), GridItem(.fixed(56), spacing: 12), GridItem(.fixed(56), spacing: 12), GridItem(.fixed(56), spacing: 12)], alignment: .leading, spacing: 10) {
                ForEach(reactionOptions, id: \.self) { option in
                    reactionButton(option: option)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func reactionButton(option: ReactionOption) -> some View {
        let isSelected = selectedReactionEmoji == option.emoji

        return Button {
            Haptics.impact(.light)
            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                selectedReactionEmoji = option.emoji
            }
        } label: {
            Text(option.emoji)
                .font(.system(size: 30))
                .frame(width: 56, height: 56)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.72))
                )
                .overlay(
                    Circle()
                        .stroke(Color.whimNearBlack.opacity(isSelected ? 0.75 : 0.22), lineWidth: isSelected ? 2.8 : 1.0)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Reaction \(option.label)")
    }

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(.instrumentSerifItalic(16))
                .foregroundStyle(Color.whimNearBlack.opacity(0.75))

            ZStack(alignment: .topLeading) {
                if note.isEmpty {
                    Text(notesHelperText)
                        .font(.instrumentSerif(17))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.38))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                }

                TextEditor(text: $note)
                    .font(.instrumentSerif(18))
                    .foregroundStyle(Color.whimNearBlack)
                    .scrollContentBackground(.hidden)
                    .frame(height: 96)
                    .padding(8)
                    .focused($isNoteFocused)
            }
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(0.78))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.whimNearBlack.opacity(0.12), lineWidth: 1)
            )
        }
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Add a photo")
                .font(.instrumentSerifItalic(16))
                .foregroundStyle(Color.whimNearBlack.opacity(0.75))

            Button {
                showPhotoPicker = true
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.68))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.whimNearBlack.opacity(0.12), lineWidth: 1)
                        )

                    if let photoImage {
                        photoImage
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "photo.on.rectangle")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundStyle(Color.whimNearBlack.opacity(0.7))
                            Text("Tap to add a photo")
                                .font(.instrumentSansMedium(15))
                                .foregroundStyle(Color.whimNearBlack.opacity(0.75))
                        }
                        .padding(.vertical, 18)
                    }

                }
                .frame(width: 120, height: 120, alignment: .leading)
            }
            .buttonStyle(.plain)
            .overlay(alignment: .topTrailing) {
                if photoImage != nil {
                    Button {
                        self.photoImage = nil
                        self.selectedPhoto = nil
                        self.capturedPhoto = nil
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 22, height: 22)
                            .background(Circle().fill(Color.whimNearBlack.opacity(0.76)))
                    }
                    .buttonStyle(.plain)
                    .padding(8)
                }
            }
        }
    }

    private var bottomActionBar: some View {
        VStack(spacing: 8) {
            Button {
                saveAndDismiss()
            } label: {
                Text("Save")
                    .font(.instrumentSansMedium(17))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.whimNearBlack)
                    )
            }
            .buttonStyle(.plain)
            .disabled(!isSaveEnabled)
            .opacity(isSaveEnabled ? 1 : 0.45)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 18)
        .background(
            LinearGradient(
                colors: [Color.white.opacity(0), Color.white],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    // MARK: - Save

    private func saveAndDismiss() {
        var media: WhimMedia? = nil

        if let uiImage = capturedPhoto,
           let jpegData = uiImage.jpegData(compressionQuality: 0.85) {
            let filename = "photo_\(UUID().uuidString).jpg"
            let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent(filename)
            if (try? jpegData.write(to: url)) != nil {
                media = .photo(filename: filename)
            }
        }

        let updated = store.saveOrUpdateToday(
            whimId: whim.id,
            feeling: selectedReaction?.feeling,
            reactionEmoji: selectedReactionEmoji,
            note: trimmedNote,
            media: media
        )
        savedCompletedWhimID = updated.id
        Haptics.success()
        didSave = true
        dismiss()
    }
}

#Preview("Reflection") {
    @Previewable @State var didSave = false
    @Previewable @State var savedID: UUID?

    ReflectionSheet(
        whim: WhimProvider.allWhims.first ?? Whim(id: "1", text: "Take a slow walk", type: .inward, illustration: "flower", activeText: "Try this", notePlaceholder: "Write a line"),
        didSave: $didSave,
        savedCompletedWhimID: $savedID
    )
    .environment(WhimStore())
}
