import SwiftUI
import PhotosUI

struct ProfileView: View {
    @Environment(WhimStore.self) private var store

    @AppStorage("profile_display_name") private var profileName: String = ""
    @AppStorage("profile_photo_filename") private var profilePhotoFilename: String = ""

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var profileUIImage: UIImage?
    @State private var showDeleteAlert = false
    @FocusState private var isNameFocused: Bool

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
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    header
                    identityBlock
                    actionRows
                    Spacer(minLength: 84)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(pageBackground)
            .navigationBarHidden(true)
        }
        .alert("Delete all local data?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                store.deleteAll()
                Haptics.impact(.medium)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently remove your completed whims, reflections, favorites, and photos from this device. This cannot be undone.")
        }
        .onAppear {
            normalizeProfileNameIfNeeded()
            loadProfileImage()
        }
        .onChange(of: selectedPhoto) {
            Task {
                await handlePhotoSelection()
            }
        }
        .onChange(of: profilePhotoFilename) {
            loadProfileImage()
        }
        .onDisappear {
            normalizeProfileNameIfNeeded()
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isNameFocused = false
                }
            }
        }
    }

    private var header: some View {
        Text("Profile")
            .font(.instrumentSerifItalic(30))
            .foregroundStyle(Color.whimNearBlack)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }

    private var identityBlock: some View {
        VStack(spacing: 14) {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                ZStack(alignment: .bottomTrailing) {
                    Group {
                        if let profileUIImage {
                            Image(uiImage: profileUIImage)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image("flower")
                                .resizable()
                                .scaledToFill()
                                .padding(16)
                                .background(Color.whimBlueBg.opacity(0.6))
                        }
                    }
                    .frame(width: 108, height: 108)
                    .clipShape(Circle())

                    Circle()
                        .fill(Color.whimNearBlack)
                        .frame(width: 30, height: 30)
                        .overlay(
                            Image(systemName: "pencil")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                        )
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Profile photo")
            .accessibilityHint("Double tap to choose a new photo")

            TextField("Your name", text: $profileName)
                .font(.instrumentSerif(28))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.whimNearBlack)
                .textInputAutocapitalization(.words)
                .disableAutocorrection(true)
                .focused($isNameFocused)
                .accessibilityLabel("Name")

        }
        .padding(.vertical, 20)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        )
    }

    private var actionRows: some View {
        VStack(spacing: 10) {
            NavigationLink(destination: NotificationsView()) {
                actionRow(icon: "bell", title: "Notifications")
            }
            .buttonStyle(.plain)
            .accessibilityHint("Manage notification preferences")

            NavigationLink(destination: ConsistencyView()) {
                actionRow(icon: "calendar", title: "Consistency")
            }
            .buttonStyle(.plain)
            .accessibilityHint("View your recent rhythm and streak")

            NavigationLink(destination: WhyThisWorksView()) {
                actionRow(icon: "lightbulb", title: "Why this works")
            }
            .buttonStyle(.plain)
            .accessibilityHint("Learn how small actions and reflection can help")

            NavigationLink(destination: FavoritesView()) {
                actionRow(icon: "heart", title: "Favorites")
            }
            .buttonStyle(.plain)
            .accessibilityHint("View your saved favorite whims")

            NavigationLink(destination: AboutView()) {
                actionRow(icon: "info.circle", title: "About")
            }
            .buttonStyle(.plain)
            .accessibilityHint("Learn about the app and local data behavior")

            NavigationLink(destination: PrivacyPolicyView()) {
                actionRow(icon: "hand.raised", title: "Privacy Policy")
            }
            .buttonStyle(.plain)
            .accessibilityHint("Review how your data is handled")

            NavigationLink(destination: SupportView()) {
                actionRow(icon: "questionmark.circle", title: "Support")
            }
            .buttonStyle(.plain)
            .accessibilityHint("Get help and contact support")

            Button {
                showDeleteAlert = true
            } label: {
                actionRow(icon: "trash", title: "Delete all local data", isDestructive: true)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Permanently removes your local data from this device")
        }
    }

    private func actionRow(icon: String, title: String, isDestructive: Bool = false) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
            Text(title)
                .instrumentSansFont(15)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .opacity(0.35)
        }
        .foregroundStyle(isDestructive ? Color.red : Color.whimNearBlack)
        .padding(.horizontal, 16)
        .frame(height: 50)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.whimPaper)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 1)
        )
    }

    private func loadProfileImage() {
        guard !profilePhotoFilename.isEmpty else {
            profileUIImage = nil
            return
        }

        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(profilePhotoFilename)
        guard let data = try? Data(contentsOf: url),
              let uiImage = UIImage(data: data) else {
            profileUIImage = nil
            return
        }
        profileUIImage = uiImage
    }

    private func handlePhotoSelection() async {
        guard let data = try? await selectedPhoto?.loadTransferable(type: Data.self),
              let uiImage = UIImage(data: data),
              let jpegData = uiImage.jpegData(compressionQuality: 0.86) else {
            return
        }

        let filename = "profile_photo.jpg"
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(filename)

        if (try? jpegData.write(to: url, options: .atomic)) != nil {
            profilePhotoFilename = filename
            profileUIImage = uiImage
        }
    }

    private func normalizeProfileNameIfNeeded() {
        let trimmed = profileName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            profileName = "Friend"
        } else if trimmed != profileName {
            profileName = trimmed
        }
    }
}
