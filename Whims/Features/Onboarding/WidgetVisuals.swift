import SwiftUI
import WhimsCore
import WhimsUI

/// A phone held straight on, sized like an iPhone 17 Pro: a titanium band, black bezel and the
/// Home Screen with the Whims widget in focus. Everything else on the Home Screen is soft, as if
/// out of focus, so the eye lands on the widget (and no real app artwork is used).
struct AngledPhone: View {
    var body: some View {
        // Native sizes in points; the whole phone scales to fit its frame.
        let outer = CGSize(width: 450, height: 920)
        ZStack {
            RoundedRectangle(cornerRadius: 86, style: .continuous)
                .fill(LinearGradient(
                    stops: [
                        .init(color: Color(white: 0.95), location: 0),
                        .init(color: Color(white: 0.74), location: 0.18),
                        .init(color: Color(white: 0.9), location: 0.42),
                        .init(color: Color(white: 0.7), location: 0.7),
                        .init(color: Color(white: 0.84), location: 1)
                    ],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
            // A long highlight down the left edge, where light hits the band.
            RoundedRectangle(cornerRadius: 86, style: .continuous)
                .strokeBorder(
                    LinearGradient(colors: [.white, .white.opacity(0)], startPoint: .leading, endPoint: .center),
                    lineWidth: 3
                )
                .blur(radius: 0.6)
            RoundedRectangle(cornerRadius: 86, style: .continuous)
                .strokeBorder(LinearGradient(
                    colors: [.white.opacity(0.95), .white.opacity(0.2), .white.opacity(0.7)],
                    startPoint: .top, endPoint: .bottom
                ), lineWidth: 2)
            // The band's inner edge catches a darker line, like polished titanium.
            RoundedRectangle(cornerRadius: 82, style: .continuous)
                .strokeBorder(Color(white: 0.42), lineWidth: 1.2)
                .padding(4.5)
            RoundedRectangle(cornerRadius: 80, style: .continuous)
                .fill(Color(white: 0.04))
                .padding(7)
            HomeScreenMock()
                .frame(width: 402, height: 874)
                .clipShape(RoundedRectangle(cornerRadius: 62, style: .continuous))
            Capsule()
                .fill(.black)
                .frame(width: 124, height: 36)
                .offset(y: -874 / 2 + 11 + 18)
            sideButtons
        }
        .frame(width: outer.width, height: outer.height)
        .compositingGroup()
        .shadow(color: Color(red: 0.08, green: 0.12, blue: 0.2).opacity(0.18), radius: 30, y: 24)
        .scaleEffect(0.667)
        .frame(width: outer.width * 0.667, height: outer.height * 0.667)
        .accessibilityHidden(true)
    }

    private var sideButtons: some View {
        ZStack {
            ForEach([(-1, -250, 34), (-1, -180, 62), (-1, -105, 62), (1, -150, 96)], id: \.1) { side, y, length in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(white: 0.7))
                    .frame(width: 4, height: CGFloat(length))
                    .offset(x: CGFloat(side) * 226, y: CGFloat(y))
            }
        }
    }
}

/// An iOS Home Screen: wallpaper, status bar, the Whims widget in focus and soft shapes for the rest.
struct HomeScreenMock: View {
    var body: some View {
        let whim = Schedule.bundled.dailyWhims(for: WhimDay(now: .now)).main
        ZStack(alignment: .top) {
            MeshGradient(width: 3, height: 3, points: [
                [0, 0], [0.55, 0], [1, 0], [0, 0.5], [0.45, 0.45], [1, 0.55], [0, 1], [0.5, 1], [1, 1]
            ], colors: [
                Color(hex6: 0xBFD9DE), Color(hex6: 0x9EC3E6), Color(hex6: 0x2F5FD0),
                Color(hex6: 0xA8DCCF), Color(hex6: 0xCFE4E8), Color(hex6: 0x3D6FE0),
                Color(hex6: 0x5CC2B6), Color(hex6: 0x6FB3D8), Color(hex6: 0x2C58C8)
            ])
            // The default wallpaper's sweeping glass curves, kept inside the screen's frame.
            .overlay {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex6: 0x2B5AD6), Color(hex6: 0x6E9BEA).opacity(0.6)],
                                startPoint: .topTrailing,
                                endPoint: .bottomLeading
                            )
                        )
                        .frame(width: 760, height: 760)
                        .offset(x: 330, y: -120)
                        .overlay {
                            Circle().stroke(.white.opacity(0.35), lineWidth: 1.5)
                                .frame(width: 760, height: 760).offset(x: 330, y: -120)
                        }
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex6: 0xA9E3D6), Color(hex6: 0x52B9B0)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 900, height: 900)
                        .offset(x: -330, y: 360)
                        .overlay {
                            Circle().stroke(.white.opacity(0.4), lineWidth: 1.5)
                                .frame(width: 900, height: 900).offset(x: -330, y: 360)
                        }
                }
            }
            .clipped()
            VStack(spacing: 0) {
                HStack {
                    Text("9:41").font(.system(size: 17, weight: .semibold))
                    Spacer()
                    HStack(spacing: 6) {
                        Image(systemName: "cellularbars")
                        Image(systemName: "wifi")
                        Image(systemName: "battery.100")
                    }
                    .accessibilityHidden(true)
                    .font(.system(size: 15, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 38)
                .padding(.top, 20)
                VStack(spacing: 6) {
                    WhimWidgetView(whim: whim, style: .medium, weekday: WhimDay(now: .now).date.formatted(.dateTime.weekday(.wide)))
                        .scaleEffect(352 / 364)
                        .frame(width: 352, height: 164)
                    label("Whims")
                }
                .padding(.top, 30)
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(64), spacing: 27), count: 4), spacing: 20) {
                    ForEach(Self.apps, id: \.name) { app in
                        VStack(spacing: 6) {
                            AppIcon(app: app)
                            label(app.name)
                        }
                    }
                }
                .padding(.top, 24)
                .padding(.horizontal, 30)
            }
        }
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.25), radius: 2)
    }

    struct App {
        let name: String
        let symbol: String
        let top: Color
        let bottom: Color
        var glyph: Color = .white
    }

    /// Everyday apps, drawn as plain icons of our own: a gradient tile and a symbol.
    static let apps: [App] = [
        App(name: "Weather", symbol: "cloud.sun.fill", top: Color(hex6: 0x4BA3F2), bottom: Color(hex6: 0x1D5FD0)),
        App(name: "Notes", symbol: "note.text", top: .white, bottom: Color(hex6: 0xF2F2F2), glyph: Color(hex6: 0xE9B10A)),
        App(name: "Calendar", symbol: "calendar", top: .white, bottom: Color(hex6: 0xF4F4F4), glyph: Color(hex6: 0xE5413B)),
        App(name: "Music", symbol: "music.note", top: Color(hex6: 0xFA5B6E), bottom: Color(hex6: 0xE5243F)),
        App(name: "Maps", symbol: "map.fill", top: Color(hex6: 0x7DD87F), bottom: Color(hex6: 0x34A853)),
        App(name: "Photos", symbol: "camera.macro", top: .white, bottom: Color(hex6: 0xF3F3F3), glyph: Color(hex6: 0xF29D38)),
        App(name: "Podcasts", symbol: "mic.fill", top: Color(hex6: 0xC07BF3), bottom: Color(hex6: 0x8A3FD9)),
        App(name: "Clock", symbol: "clock.fill", top: Color(hex6: 0x2B2B2F), bottom: Color(hex6: 0x0E0E10))
    ]
}

/// A Home Screen icon: a continuous squircle with a soft top light, like iOS 26's.
private struct AppIcon: View {
    let app: HomeScreenMock.App

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 15, style: .continuous)
        ZStack {
            shape.fill(LinearGradient(colors: [app.top, app.bottom], startPoint: .top, endPoint: .bottom))
            Image(systemName: app.symbol)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(app.glyph)
                .symbolRenderingMode(.monochrome)
            // The glassy rim iOS 26 gives every icon.
            shape.strokeBorder(
                LinearGradient(
                    colors: [.white.opacity(0.7), .white.opacity(0.05), .white.opacity(0.3)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: 1
            )
        }
        .frame(width: 64, height: 64)
        .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
        .accessibilityHidden(true)
    }
}

/// The medium Whims widget: today's whim on its own paint, with its character.
struct WidgetMock: View {
    var body: some View {
        let whim = Schedule.bundled.dailyWhims(for: WhimDay(now: .now)).main
        let ramp = Palette.ramp(for: whim.kind)
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                Text(WhimDay(now: .now).date.formatted(.dateTime.weekday(.wide)))
                    .whimsType(.caption)
                    .foregroundStyle(Palette.ink.opacity(0.6))
                Text(whim.text)
                    .whimsType(.title2)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            CharacterView(kind: whim.kind)
                .frame(width: 96, height: 96)
        }
        .padding(18)
        .frame(width: 346, height: 164, alignment: .topLeading)
        .background {
            ZStack {
                Color.white
                LinearGradient(colors: [ramp.wash, ramp.soft.opacity(0.9), ramp.wash], startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

private extension Color {
    init(hex6: UInt32) {
        self.init(red: Double((hex6 >> 16) & 0xFF) / 255, green: Double((hex6 >> 8) & 0xFF) / 255, blue: Double(hex6 & 0xFF) / 255)
    }
}
