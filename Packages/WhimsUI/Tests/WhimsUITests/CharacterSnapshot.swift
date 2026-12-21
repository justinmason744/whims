import SwiftUI
import Testing
@testable import WhimsCore
@testable import WhimsUI

/// Renders a contact sheet of characters to a PNG for visual review. Runs only when
/// `WHIMS_SNAPSHOT_DIR` is set, so CI skips it.
@MainActor
struct CharacterSnapshot {
    @Test func contactSheet() throws {
        guard let directory = ProcessInfo.processInfo.environment["WHIMS_SNAPSHOT_DIR"] else { return }
        let sheet = VStack(spacing: 8) {
            ForEach([CharacterMood.waiting, .holding, .done], id: \.self) { mood in
                HStack(spacing: 8) {
                    ForEach(Kind.allCases, id: \.self) { kind in
                        Canvas { context, size in
                            CharacterRenderer.draw(
                                CharacterSpec(
                                    body: BodyShape(kind),
                                    mood: mood,
                                    paint: Palette.ramp(for: kind),
                                    paintAngle: kind.paintAngle
                                ),
                                in: context, center: CGPoint(x: size.width / 2, y: size.height / 2), size: size.width * 0.62,
                                time: 0, boil: 0, reveal: 1, style: .standard, moving: false
                            )
                        }
                        .frame(width: 160, height: 160)
                    }
                }
            }
            HStack(spacing: 8) {
                ForEach(Expression.allCases, id: \.self) { expression in
                    Canvas { context, size in
                        CharacterRenderer.draw(
                            CharacterSpec(body: .star, face: .expression(expression), paint: Palette.ramp(for: .stranger)),
                            in: context, center: CGPoint(x: size.width / 2, y: size.height / 2), size: size.width * 0.62,
                            time: 0, boil: 0, reveal: 1, style: .standard, moving: false
                        )
                    }
                    .frame(width: 90, height: 90)
                }
            }
            HStack(spacing: 8) {
                ForEach([0.15, 0.3, 0.45, 0.6, 0.75, 0.9], id: \.self) { step in
                    Canvas { context, size in
                        CharacterRenderer.draw(
                            CharacterSpec(body: .heart, paint: Palette.ramp(for: .sayIt), paintAngle: 1.5),
                            in: context, center: CGPoint(x: size.width / 2, y: size.height / 2), size: size.width * 0.62,
                            time: 0, boil: 0, reveal: step, style: .standard, moving: false
                        )
                    }
                    .frame(width: 120, height: 120)
                }
            }
        }
        .padding(20)
        .background(Color(white: 0.95))
        let renderer = ImageRenderer(content: sheet)
        renderer.scale = 2
        let image = try #require(renderer.cgImage)
        let url = URL(fileURLWithPath: directory).appendingPathComponent("characters.png")
        let destination = try #require(CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        #expect(CGImageDestinationFinalize(destination))
    }
}
