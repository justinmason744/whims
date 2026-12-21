import SwiftUI

struct WhimDetailView: View {
    let completed: CompletedWhim

    @Environment(WhimStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false
    @State private var cardAppeared = false

    var body: some View {
        VStack(spacing: 0) {
            // Top bar
            topBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Date header
                    Text(formattedDate)
                        .font(.instrumentSerifItalic(18))
                        .foregroundStyle(Color.whimNearBlack.opacity(0.5))
                        .padding(.top, 16)

                    // Scrapbook card
                    WhimCard(completed: completed)
                        .padding(.horizontal, 32)
                        .opacity(cardAppeared ? 1 : 0)
                        .offset(y: cardAppeared ? 0 : 24)

                    Spacer(minLength: 32)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whimBlueBg.ignoresSafeArea())
        .navigationBarHidden(true)
        .alert("Delete this whim?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                store.delete(completed)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently remove this whim and its reflection. This cannot be undone.")
        }
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                cardAppeared = true
            }
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.whimNearBlack)
            }

            Spacer()

            Menu {
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Label("Delete whim", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.whimNearBlack)
            }
        }
        .frame(height: 44)
        .padding(.horizontal, 24)
    }

    // MARK: - Helpers

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: completed.date)
    }
}
