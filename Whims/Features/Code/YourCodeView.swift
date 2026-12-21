import CoreImage.CIFilterBuiltins
import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// Your code: today's whim and a QR that makes a friend request when scanned. White, almost no chrome.
struct YourCodeView: View {
    let whim: Whim?
    var me: Person?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.services) private var services
    @State private var link: URL?
    @State private var loadedMe: Person?
    @State private var shown = false

    private var person: Person? { me ?? loadedMe }

    var body: some View {
        NavigationStack {
            ZStack {
                Ground()
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    card
                        .scaleEffect(shown ? 1 : 0.94)
                        .opacity(shown ? 1 : 0)
                    Spacer(minLength: 0)
                    if let link {
                        ShareLink(item: link, message: Text(shareMessage)) {
                            Label("Share my code", systemImage: "square.and.arrow.up")
                                .whimsType(.bodyLarge)
                                .frame(maxWidth: .infinity)
                                .frame(height: 30)
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Spacing.xLarge)
                        .padding(.bottom, Spacing.large)
                    }
                }
            }
            .foregroundStyle(Palette.ink)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
        .task {
            link = await services.account.codeLink()
            if me == nil { loadedMe = await services.account.account().me }
            withAnimation(.spring(duration: 0.6, bounce: 0.25).delay(0.15)) { shown = true }
        }
    }

    private var shareMessage: String {
        guard let whim else { return "Do a small kind thing with me every day on Whims." }
        return "Today's whim: \(whim.text) Do it with me on Whims."
    }

    /// The card a friend scans: who you are, and today's whim as the reason to join.
    private var card: some View {
        VStack(spacing: 18) {
            ZStack {
                if let link, let qr = QRCode.image(for: link.absoluteString) {
                    Image(uiImage: qr)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .accessibilityLabel("Your friend code")
                }
                Circle().fill(.white).frame(width: 70, height: 70)
                if let person {
                    FriendFace(size: 58) { RefImage(ref: person.avatar) }
                }
            }
            .frame(width: 210, height: 210)
            VStack(spacing: 2) {
                Text(person?.firstName ?? "")
                    .whimsType(.title2)
                Text("Scan to be friends on Whims")
                    .whimsType(.caption)
                    .foregroundStyle(Palette.ink.opacity(0.55))
            }
            if let whim {
                HStack(spacing: 10) {
                    CharacterView(kind: whim.kind, mood: .done)
                        .frame(width: 52, height: 52)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Today's whim")
                            .whimsType(.caption)
                            .foregroundStyle(Palette.ramp(for: whim.kind).deep)
                        Text(whim.text)
                            .whimsType(.bodyMedium)
                            .fontWeight(.medium)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(12)
                .background(Palette.ramp(for: whim.kind).wash, in: RoundedRectangle(cornerRadius: Radius.medium, style: .continuous))
            }
        }
        .padding(22)
        .frame(width: 300)
        .background(.white, in: RoundedRectangle(cornerRadius: Radius.large, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 24, y: 8)
    }
}

enum QRCode {
    static func image(for string: String) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "H"
        guard let output = filter.outputImage?.transformed(by: CGAffineTransform(scaleX: 10, y: 10)),
              let cgImage = CIContext().createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
