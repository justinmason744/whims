import SwiftUI

struct FavoritesView: View {
    @Environment(WhimStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var didAppear = false

    private var favoriteWhims: [CompletedWhim] {
        store.completedWhims
            .filter(\.isFavorite)
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                topBar
                intro

                if favoriteWhims.isEmpty {
                    emptyState
                } else {
                    VStack(spacing: 14) {
                        ForEach(Array(favoriteWhims.enumerated()), id: \.element.id) { index, completed in
                            favoriteCard(for: completed, index: index)
                        }
                    }
                }

                Spacer(minLength: 28)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whimBlueBg.ignoresSafeArea())
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if reduceMotion {
                didAppear = true
            } else {
                withAnimation(.easeOut(duration: 0.35)) {
                    didAppear = true
                }
            }
        }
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

    private var intro: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Favorites")
                .font(.instrumentSerifItalic(34))
                .foregroundStyle(Color.whimNearBlack)

            Text("A curated shelf of the moments you want to keep close.")
                .instrumentSansFont(15)
                .foregroundStyle(Color.whimNearBlack.opacity(0.7))

            HStack(spacing: 8) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color(red: 0.78, green: 0.21, blue: 0.27))
                Text("Saved whims stay here until you remove them.")
                    .instrumentSansFont(12)
                    .foregroundStyle(Color.whimNearBlack.opacity(0.55))
            }
            .padding(.top, 2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.05), radius: 7, y: 2)
        )
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("No favorites yet")
                .font(.instrumentSerif(28))
                .foregroundStyle(Color.whimNearBlack)

            Text("Save the moments you want to come back to. Open any past whim and tap the heart.")
                .instrumentSansFont(15)
                .foregroundStyle(Color.whimNearBlack.opacity(0.66))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.05), radius: 7, y: 2)
        )
    }

    private func favoriteCard(for completed: CompletedWhim, index: Int) -> some View {
        let whim = WhimProvider.allWhims.first(where: { $0.id == completed.whimId })

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Text(fullDateText(for: completed.date))
                    .instrumentSansFont(12)
                    .foregroundStyle(Color.whimNearBlack.opacity(0.55))

                Spacer()

                Button {
                    Haptics.impact(.light)
                    _ = store.toggleFavorite(for: completed.id)
                } label: {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(red: 0.78, green: 0.21, blue: 0.27))
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color.white.opacity(0.75)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove from favorites")
            }

            Text(whim?.text ?? "Whim")
                .font(.instrumentSerif(24))
                .foregroundStyle(Color.whimNearBlack)
                .fixedSize(horizontal: false, vertical: true)

            if let note = completed.note, !note.isEmpty {
                Text(note)
                    .instrumentSansFont(14)
                    .foregroundStyle(Color.whimNearBlack.opacity(0.64))
                    .lineLimit(3)
            }

            visualPreview(for: completed, whim: whim)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        )
        .rotationEffect(.degrees(stableRotation(from: completed.id, salt: 2, range: -1.3...1.3)))
        .opacity(didAppear ? 1 : 0)
        .offset(y: didAppear ? 0 : 10)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.3).delay(0.03 * Double(index)), value: didAppear)
    }

    @ViewBuilder
    private func visualPreview(for completed: CompletedWhim, whim: Whim?) -> some View {
        if case .photo(let filename) = completed.media,
           let image = loadWhimImage(filename: filename) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 170)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        } else if let whim {
            Image(whim.illustration)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func fullDateText(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }
}

#Preview {
    NavigationStack {
        FavoritesView()
            .environment(WhimStore())
    }
}
