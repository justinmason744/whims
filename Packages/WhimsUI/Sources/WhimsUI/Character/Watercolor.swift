import CoreGraphics
import SwiftUI

/// Real watercolor under a character: three translucent, off-register washes with rough human
/// edges, pigment pooled at the rim, a faint bleed into the paper, lighter blooms and paper grain.
enum Watercolor {
    static func paint(
        _ context: GraphicsContext,
        shape: [CGPoint],
        ramp: Ramp,
        angle: CGFloat,
        seed: Int,
        scale: CGFloat,
        alpha: Double
    ) {
        guard alpha > 0, shape.count > 2 else { return }
        let box = bounds(shape)
        let center = CGPoint(x: box.midX, y: box.midY)
        let size = max(box.width, box.height)
        func scaled(_ points: [CGPoint]) -> [CGPoint] {
            points.map { CGPoint(x: center.x + ($0.x - center.x) * scale, y: center.y + ($0.y - center.y) * scale) }
        }

        context.drawLayer { layer in
            layer.opacity = alpha
            // Bleed: a feathered halo where the wet edge crept into the paper.
            layer.drawLayer { halo in
                halo.addFilter(.blur(radius: max(1.5, size * 0.03)))
                halo.opacity = 0.22
                let spread = scaled(rough(shape, center: center, seed: seed * 5, amount: 0.05))
                    .map { CGPoint(x: center.x + ($0.x - center.x) * 1.04, y: center.y + ($0.y - center.y) * 1.04) }
                halo.fill(Pen.smooth(spread), with: .color(ramp.mid))
            }
            // Three washes, each a little off-register.
            let washes: [(index: Int, amount: CGFloat, opacity: Double, offset: CGSize)] = [
                (0, 0.03, 0.6, .zero),
                (1, 0.045, 0.45, CGSize(width: size * 0.018, height: -size * 0.012)),
                (2, 0.022, 0.38, CGSize(width: -size * 0.01, height: size * 0.016))
            ]
            for wash in washes {
                var copy = layer
                copy.translateBy(x: wash.offset.width, y: wash.offset.height)
                copy.clip(to: Pen.smooth(scaled(rough(shape, center: center, seed: seed * 7 + wash.index * 31, amount: wash.amount))))
                copy.opacity = wash.opacity
                copy.fill(
                    Path(box.insetBy(dx: -10, dy: -10)),
                    with: shading(ramp: ramp, box: box, angle: angle + CGFloat(wash.index) * 0.4)
                )
            }

            let edge = Pen.smooth(scaled(rough(shape, center: center, seed: seed * 7, amount: 0.026)))
            var inside = layer
            inside.clip(to: edge)
            // Pooled pigment along the edge.
            inside.drawLayer { rim in
                rim.addFilter(.blur(radius: max(0.8, size * 0.01)))
                rim.opacity = 0.5
                rim.stroke(edge, with: .color(ramp.strong), lineWidth: size * 0.035)
            }
            var random = InkRandom(seed: seed * 3)
            inside.blendMode = .destinationOut
            // One side thins toward the paper.
            let thin = random.next() * .pi * 2
            let reach = CGPoint(x: cos(thin) * size * 0.5, y: sin(thin) * size * 0.5)
            inside.fill(
                Path(box.insetBy(dx: -10, dy: -10)),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: .black.opacity(0), location: 0),
                        .init(color: .black.opacity(0.08), location: 0.55),
                        .init(color: .black.opacity(0.55), location: 1)
                    ]),
                    startPoint: CGPoint(x: center.x - reach.x, y: center.y - reach.y),
                    endPoint: CGPoint(x: center.x + reach.x, y: center.y + reach.y)
                )
            )
            // Blooms: lighter puddles where water pushed pigment aside.
            for _ in 0 ..< 4 {
                let bloom = CGPoint(x: center.x + random.centered() * box.width * 0.55, y: center.y + random.centered() * box.height * 0.55)
                let radius = size * (0.08 + random.next() * 0.12)
                inside.fill(
                    Path(ellipseIn: CGRect(x: bloom.x - radius, y: bloom.y - radius, width: radius * 2, height: radius * 2)),
                    with: .radialGradient(
                        Gradient(stops: [
                            .init(color: .black.opacity(0.32), location: 0),
                            .init(color: .black.opacity(0.14), location: 0.75),
                            .init(color: .black.opacity(0), location: 0.86)
                        ]),
                        center: bloom, startRadius: 0, endRadius: radius
                    )
                )
            }
            // Paper grain.
            inside.opacity = 0.3
            let tile: CGFloat = 48
            var y = box.minY - 10
            while y < box.maxY + 10 {
                var x = box.minX - 10
                while x < box.maxX + 10 {
                    inside.draw(Grain.image, in: CGRect(x: x, y: y, width: tile, height: tile))
                    x += tile
                }
                y += tile
            }
        }
    }

    /// The paint itself: the ramp laid across the shape at the paint's own angle, with a light ribbon.
    private static func shading(ramp: Ramp, box: CGRect, angle: CGFloat) -> GraphicsContext.Shading {
        let center = CGPoint(x: box.midX, y: box.midY)
        let reach = max(box.width, box.height) * 0.62
        let direction = CGPoint(x: cos(angle) * reach, y: sin(angle) * reach)
        return .linearGradient(
            Gradient(colors: [ramp.strong, ramp.mid, ramp.soft, ramp.mid]),
            startPoint: CGPoint(x: center.x - direction.x, y: center.y - direction.y),
            endPoint: CGPoint(x: center.x + direction.x, y: center.y + direction.y)
        )
    }

    /// The edge of a wash: never a clean vector curve.
    static func rough(_ points: [CGPoint], center: CGPoint, seed: Int, amount: CGFloat) -> [CGPoint] {
        var random = InkRandom(seed: seed)
        let phases = (0 ..< 4).map { _ in random.next() * 6 }
        return points.map { point in
            let dx = point.x - center.x, dy = point.y - center.y
            let angle = atan2(dy, dx)
            let wobble = 0.55 * sin(angle * 7 + phases[0]) + 0.35 * sin(angle * 11 + phases[1])
                + 0.25 * sin(angle * 17 + phases[2]) + 0.4 * random.centered()
            let factor = 1 + amount * wobble
            return CGPoint(x: center.x + dx * factor, y: center.y + dy * factor)
        }
    }

    static func bounds(_ points: [CGPoint]) -> CGRect {
        guard let first = points.first else { return .zero }
        var minX = first.x, minY = first.y, maxX = first.x, maxY = first.y
        for point in points {
            minX = min(minX, point.x)
            minY = min(minY, point.y)
            maxX = max(maxX, point.x)
            maxY = max(maxY, point.y)
        }
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
}

/// A small tile of paper grain, made once.
enum Grain {
    nonisolated(unsafe) static let image: Image = {
        let side = 96
        var random = InkRandom(seed: 99)
        guard let context = CGContext(
            data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return Image(systemName: "circle") }
        for _ in 0 ..< 1300 {
            context.setFillColor(CGColor(gray: 0, alpha: 0.15 + random.next() * 0.5))
            let speck = 0.4 + random.next() * 1.1
            context.fill(CGRect(x: random.next() * CGFloat(side), y: random.next() * CGFloat(side), width: speck, height: speck))
        }
        context.setStrokeColor(CGColor(gray: 0, alpha: 0.22))
        context.setLineWidth(0.5)
        for _ in 0 ..< 14 {
            let x = random.next() * CGFloat(side), y = random.next() * CGFloat(side)
            context.move(to: CGPoint(x: x, y: y))
            context.addLine(to: CGPoint(x: x + random.centered() * 14, y: y + random.centered() * 14))
            context.strokePath()
        }
        guard let image = context.makeImage() else { return Image(systemName: "circle") }
        return Image(decorative: image, scale: 2)
    }()
}
