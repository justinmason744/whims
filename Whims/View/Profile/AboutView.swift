import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    private var versionString: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var buildString: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                topBar

                Text("About")
                    .font(.instrumentSerifItalic(34))
                    .foregroundStyle(Color.whimNearBlack)

                section(title: "Whims") {
                    Text("Whims is a gentle daily practice: one small action and one short reflection.")
                }

                section(title: "Local-first by design") {
                    Text("Your profile name, reflections, photos, and favorites are stored on this device. Whims does not require an account in this version.")
                }

                section(title: "Version") {
                    Text("App version \(versionString) (build \(buildString))")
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

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.instrumentSerif(24))
                .foregroundStyle(Color.whimNearBlack)

            content()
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
        AboutView()
    }
}
