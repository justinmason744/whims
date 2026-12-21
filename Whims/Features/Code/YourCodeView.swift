import CoreImage.CIFilterBuiltins
import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// Your code: today's whim and a QR that makes a friend request when scanned. White, almost no chrome.
struct YourCodeView: View {
    let whim: Whim?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.services) private var services
    @State private var link: URL?
    @State private var me: Person?

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.xxLarge) {
                Spacer(minLength: 0)
                if let whim {
                    Text(whim.text)
                        .whimsType(.whim)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 280)
                }
                VStack(spacing: Spacing.small) {
                    ZStack {
                        if let link, let qr = QRCode.image(for: link.absoluteString) {
                            Image(uiImage: qr)
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .accessibilityLabel("Your friend code")
                        }
                        Circle().fill(.white).frame(width: 64, height: 64)
                        CharacterView(kind: whim?.kind ?? .stranger, mood: .done)
                            .frame(width: 56, height: 56)
                    }
                    .frame(width: 220, height: 220)
                    Text(me?.name ?? "")
                        .whimsType(.title2)
                }
                .padding(Spacing.large)
                .background(.white, in: RoundedRectangle(cornerRadius: Radius.large, style: .continuous))
                .shadow(color: .black.opacity(0.04), radius: 12, y: 2)
                if let link {
                    ShareLink(item: link) {
                        Label("Share", systemImage: "square.and.arrow.up").whimsType(.bodyMedium)
                    }
                    .buttonStyle(.glass)
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
        .task {
            link = await services.account.codeLink()
            me = await services.account.account().me
        }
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
