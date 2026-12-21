import SwiftUI
import UIKit

struct SupportView: View {
    @Environment(\.dismiss) private var dismiss

    private let supportEmail = "support@whims.app"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                topBar

                Text("Support")
                    .font(.instrumentSerifItalic(34))
                    .foregroundStyle(Color.whimNearBlack)

                section(
                    title: "Need help?",
                    body: "If something feels off, send us a quick note with what happened. We’ll do our best to help."
                )

                Button {
                    composeEmail()
                } label: {
                    Text(supportEmail)
                        .instrumentSansMediumFont(15)
                        .foregroundStyle(Color.whimNearBlack)
                        .underline()
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens your email app")

                section(
                    title: "Quick note",
                    body: "Whims is local-first in this version. If you delete local data, it cannot be restored."
                )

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

    private func composeEmail() {
        let encoded = supportEmail.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? supportEmail
        guard let url = URL(string: "mailto:\(encoded)"), UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url)
    }
}

#Preview {
    NavigationStack {
        SupportView()
    }
}
