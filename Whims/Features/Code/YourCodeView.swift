import CoreImage.CIFilterBuiltins
import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

/// Your code: today's whim on top as the reason to join, then the code itself in ink on the ground,
/// your face in its middle and your name under it. No card, no instructions.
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
                    if let whim {
                        VStack(spacing: Spacing.xSmall) {
                            CharacterView(kind: whim.kind, mood: .done, reveal: true)
                                .frame(width: 96, height: 96)
                            Text("Today's whim")
                                .font(FeedType.meta())
                                .foregroundStyle(Palette.ink.opacity(0.5))
                            Text(whim.text)
                                .whimsType(.title2)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, Spacing.xxLarge)
                        }
                        .padding(.top, Spacing.xSmall)
                    }
                    Spacer(minLength: 0)
                    code
                        .scaleEffect(shown ? 1 : 0.96)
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

    /// The code a friend scans, in ink straight on the ground, with your face and name.
    private var code: some View {
        VStack(spacing: Spacing.medium) {
            ZStack {
                if let link, let qr = QRCode.image(for: link.absoluteString) {
                    Image(uiImage: qr)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .accessibilityLabel("Your friend code")
                }
                Circle().fill(Color(red: 0.97, green: 0.975, blue: 0.98)).frame(width: 68, height: 68)
                if let person {
                    FriendFace(size: 56) { RefImage(ref: person.avatar) }
                }
            }
            .frame(width: 224, height: 224)
            Text(person?.firstName ?? "")
                .whimsType(.title2)
        }
    }
}

enum QRCode {
    static func image(for string: String) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "H"
        // Ink modules on nothing, so the code sits right on the ground.
        let tint = CIFilter.falseColor()
        tint.inputImage = filter.outputImage
        tint.color0 = CIColor(red: 0.07, green: 0.07, blue: 0.09)
        tint.color1 = CIColor(red: 1, green: 1, blue: 1, alpha: 0)
        guard let output = tint.outputImage?.transformed(by: CGAffineTransform(scaleX: 10, y: 10)),
              let cgImage = CIContext().createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
