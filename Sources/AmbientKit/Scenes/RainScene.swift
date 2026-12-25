import SwiftUI

/// A city at night, out of focus behind a window with rain on it.
public struct RainScene: View {
    public init() {}

    public var body: some View {
        ZStack {
            StillLayer { context, size in
                context.fillSky([(0, 0x0A1022), (0.6, 0x1B2340), (1, 0x2A2440)], width: size.width, bottom: size.height)
            }
            MovingLayer { context, size, time in
                context.blendMode = .plusLighter
                Self.drawLights(in: context, size: size, time: time)
                Self.drawRain(in: context, size: size, time: time)
            }
            .blendMode(.plusLighter)
            MovingLayer { context, size, time in
                Self.drawDrops(in: context, size: size, time: time)
            }
        }
        .sceneFrame()
    }

    private static let colors: [UInt32] = [0xFF8A3D, 0xFFC24B, 0xFF4F5E, 0x3EC7FF, 0x7B6CFF, 0xFFE2A0, 0x35D6A0]

    private static func drawLights(in context: GraphicsContext, size: SceneSize, time: Double) {
        var random = SeededRandom(seed: 77)
        for _ in 0..<90 {
            let x = random.next(in: -0.02...1.02) * size.width
            let y = size.height * (0.38 + 0.5 * pow(random.next(), 0.8))
            let radius = size.height * random.next(in: 0.022...0.075)
            let hex = colors[Int(random.next() * Double(colors.count))]
            let phase = random.next() * 2 * .pi
            let light = 0.26 + 0.14 * sin(time * 0.5 + phase)
            // Lights out of focus are a little brighter at the edge than in the middle.
            let gradient = Gradient(stops: [
                .init(color: Color(hex: hex, opacity: light * 0.75), location: 0),
                .init(color: Color(hex: hex, opacity: light), location: 0.82),
                .init(color: Color(hex: hex, opacity: 0), location: 1)
            ])
            context.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                with: .radialGradient(gradient, center: CGPoint(x: x, y: y), startRadius: 0, endRadius: radius)
            )
        }
    }

    private static func drawRain(in context: GraphicsContext, size: SceneSize, time: Double) {
        var random = SeededRandom(seed: 4)
        for _ in 0..<260 {
            let near = random.next()
            let start = random.next(in: -0.05...1.1)
            let fall = fraction(random.next() + time * mix(0.75, 1.7, near) * 0.62)
            let y = mix(-0.1, 1.1, fall) * size.height
            let x = start * size.width - y * 0.10
            let length = size.height * mix(0.025, 0.085, near)
            var path = Path()
            path.move(to: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x + length * 0.10, y: y - length))
            context.stroke(
                path,
                with: .color(Color(hex: 0xCFE0FF, opacity: mix(0.10, 0.34, near))),
                style: StrokeStyle(lineWidth: mix(1, 2.4, near) * size.height / 1080, lineCap: .round)
            )
        }
    }

    /// Drops on the window. Most of them stay where they are, some get heavy and run down.
    private static func drawDrops(in context: GraphicsContext, size: SceneSize, time: Double) {
        let unit = size.height / 1080
        var random = SeededRandom(seed: 9)
        for _ in 0..<150 {
            let x = random.next() * size.width
            let life = random.next(in: 9...26)
            let age = fraction(time / life + random.next())
            let radius = random.next(in: 2.5...9) * unit
            let runs = random.next() < 0.28
            let start = random.next() * size.height
            let y = start + (runs ? pow(age, 3) * size.height * 0.6 : 0)
            let opacity = min(1, age * 8) * min(1, (1 - age) * 8)
            if runs, age > 0.4 {
                context.fill(
                    Path(CGRect(x: x - radius * 0.45, y: start, width: radius * 0.9, height: y - start)),
                    with: .linearGradient(
                        Gradient(colors: [.white.opacity(0), .white.opacity(0.10 * opacity)]),
                        startPoint: CGPoint(x: x, y: start),
                        endPoint: CGPoint(x: x, y: y)
                    )
                )
            }
            // A drop shows the world upside down: dark on top, light at the bottom.
            context.fill(
                Path(ellipseIn: CGRect(x: x - radius, y: y - radius * 1.2, width: radius * 2, height: radius * 2.4)),
                with: .linearGradient(
                    Gradient(colors: [Color(hex: 0x0A1022, opacity: 0.55 * opacity), Color(hex: 0xE8F0FF, opacity: 0.55 * opacity)]),
                    startPoint: CGPoint(x: x, y: y - radius),
                    endPoint: CGPoint(x: x, y: y + radius * 1.2)
                )
            )
            context.fillCircle(x: x - radius * 0.3, y: y + radius * 0.55, radius: radius * 0.2, color: .white.opacity(0.8 * opacity))
        }
    }
}
