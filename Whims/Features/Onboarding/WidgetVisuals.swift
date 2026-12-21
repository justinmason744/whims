import SwiftUI
import WhimsCore
import WhimsUI

/// A phone with today's widget, tilted toward the viewer.
struct AngledPhone: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 58, style: .continuous)
        ZStack {
            ForEach([12, 9, 6, 3], id: \.self) { depth in
                shape
                    .fill(LinearGradient(
                        colors: [Color(white: 0.9), Color(white: 0.64), Color(white: 0.95), Color(white: 0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .offset(x: CGFloat(depth) * 0.5, y: CGFloat(depth) * 0.9)
            }
            shape.fill(Color(white: 0.05))
                .overlay(shape.strokeBorder(Color(white: 0.8), lineWidth: 1.5))
            HomeScreenMock()
                .clipShape(RoundedRectangle(cornerRadius: 48, style: .continuous))
                .padding(9)
            LinearGradient(stops: [
                .init(color: .white.opacity(0), location: 0.3),
                .init(color: .white.opacity(0.22), location: 0.42),
                .init(color: .white.opacity(0), location: 0.52)
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
                .clipShape(shape)
                .allowsHitTesting(false)
        }
        .frame(width: 390, height: 800)
        .shadow(color: Color(red: 0.08, green: 0.12, blue: 0.2).opacity(0.28), radius: 26, x: 26, y: 40)
        .rotation3DEffect(.degrees(-12), axis: (0, 0, 1))
        .rotation3DEffect(.degrees(30), axis: (1, 0, 0), perspective: 0.6)
        .rotation3DEffect(.degrees(-14), axis: (0, 1, 0), perspective: 0.6)
        .scaleEffect(0.78)
        .offset(x: 30, y: 60)
        .mask(LinearGradient(
            stops: [.init(color: .black, location: 0.7), .init(color: .clear, location: 1)],
            startPoint: .top,
            endPoint: .bottom
        ))
        .accessibilityHidden(true)
    }
}

/// A Home Screen with the medium Whims widget at the top.
struct HomeScreenMock: View {
    var body: some View {
        ZStack(alignment: .top) {
            MeshGradient(width: 3, height: 3, points: [
                [0, 0], [0.5, 0], [1, 0], [0, 0.5], [0.4, 0.55], [1, 0.5], [0, 1], [0.5, 1], [1, 1]
            ], colors: [
                Color(hex6: 0xE89AB0), Color(hex6: 0xF3B9C6), Color(hex6: 0xF8D3D6),
                Color(hex6: 0xF3B9C6), Color(hex6: 0xF8D3D6), Color(hex6: 0xDCD3EE),
                Color(hex6: 0xDCD3EE), Color(hex6: 0xB9C9F0), Color(hex6: 0xB9C9F0)
            ])
            VStack(spacing: 22) {
                HStack {
                    Text("9:41").font(.system(size: 17, weight: .semibold)).foregroundStyle(.white)
                    Spacer()
                }
                .padding(.horizontal, 30)
                .padding(.top, 14)
                WidgetMock()
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 16) {
                    ForEach(HomeScreenMock.apps, id: \.0) { name, symbol, tint in
                        VStack(spacing: 5) {
                            Image(systemName: symbol)
                                .font(.system(size: 26, weight: .medium))
                                .foregroundStyle(.white)
                                .accessibilityHidden(true)
                                .frame(width: 62, height: 62)
                                .background(tint.gradient, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                            Text(name).font(.system(size: 12, weight: .medium)).foregroundStyle(.white)
                        }
                    }
                }
                .padding(.horizontal, 22)
            }
        }
    }

    static let apps: [(String, String, Color)] = [
        ("Calendar", "calendar", .red), ("Photos", "photo.on.rectangle", .orange), ("Weather", "cloud.sun.fill", .blue),
        ("Clock", "clock.fill", .black), ("Maps", "map.fill", .green), ("Notes", "note.text", .yellow),
        ("Settings", "gearshape.fill", .gray), ("Music", "music.note", .pink)
    ]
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
