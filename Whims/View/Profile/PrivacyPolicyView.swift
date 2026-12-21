import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss

    private let privacyURLString = "https://whims.app/privacy"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                topBar

                Text("Privacy Policy")
                    .font(.instrumentSerifItalic(34))
                    .foregroundStyle(Color.whimNearBlack)

                section(
                    title: "What we store",
                    body: "Whims stores your display name, completed whims, reflections, favorites, and optional photos locally on your device."
                )

                section(
                    title: "Notifications",
                    body: "If you enable notifications, Whims uses iOS notification permission to send local reminders. You can change this anytime in Settings."
                )

                section(
                    title: "No account required",
                    body: "This version does not require sign-in and does not sync your data to a cloud account."
                )

                section(
                    title: "Control your data",
                    body: "You can delete all local app data at any time from Profile > Delete all local data."
                )

                if let url = URL(string: privacyURLString) {
                    Link("Open full policy online", destination: url)
                        .instrumentSansMediumFont(15)
                        .foregroundStyle(Color.whimNearBlack)
                        .padding(.top, 2)
                }

                Spacer(minLength: 32)
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.whimBlueBg.ignoresSafeArea())
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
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
            .accessibilityLabel("Back")

            Spacer()
        }
    }

    private func section(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.instrumentSerif(24))
                .foregroundStyle(Color.whimNearBlack)
            Text(body)
                .instrumentSansFont(14)
                .foregroundStyle(Color.whimNearBlack.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)

            Divider()
                .overlay(Color.whimNearBlack.opacity(0.15))
                .padding(.top, 4)
        }
    }
}

#Preview {
    NavigationStack {
        PrivacyPolicyView()
    }
}
