import SwiftUI

/// The Milky Way over a forest. The sky turns slowly, and every now and then a star falls.
public struct StarsScene: View {
    public init() {}

    public var body: some View {
        ZStack {
            StillLayer { context, size in
                context.fillSky([(0, 0x04061A), (0.6, 0x101B45), (1, 0x2B2A5E)], width: size.width, bottom: size.height)
                context.blendMode = .plusLighter
                Self.drawMilkyWay(in: context, size: size)
            }
            MovingLayer { context, size, time in
                context.blendMode = .plusLighter
                Self.drawStars(in: context, size: size, time: time)
                Self.drawFallingStar(in: context, size: size, time: time)
            }
            .blendMode(.plusLighter)
            StillLayer { context, size in
                context.ridge(line: 0.90, height: 0.06, seed: 31, hex: 0x0A0D26, in: size)
                context.trees(line: 0.93, count: 44, height: 0.10, hex: 0x04060F, in: size)
            }
        }
        .sceneFrame()
    }

    private static func drawMilkyWay(in context: GraphicsContext, size: SceneSize) {
        let colors: [UInt32] = [0x6E6BFF, 0xB56CFF, 0x4E9BFF]
        var random = SeededRandom(seed: 21)
        for index in 0..<46 {
            let along = random.next(in: -0.15...1.15)
            let beside = (random.next() + random.next() - 1) * 0.16
            context.glow(
                x: size.width * along,
                y: size.height * (1.02 - along * 0.98 + beside),
                radius: size.height * random.next(in: 0.12...0.26),
                hex: colors[index % 3],
                opacity: 0.075
            )
        }
    }

    private static func drawStars(in context: GraphicsContext, size: SceneSize, time: Double) {
        let unit = size.height / 1080
        // The sky turns around a point just under the horizon.
        let center = CGPoint(x: size.width / 2, y: size.height * 1.05)
        let reach = hypot(center.x, center.y)
        var random = SeededRandom(seed: 5)
        for _ in 0..<620 {
            let distance = random.next().squareRoot() * reach
            let angle = random.next() * 2 * .pi + time * 0.0035
            let radius = (pow(random.next(), 5) * 2.6 + 0.8) * unit
            let phase = random.next() * 2 * .pi
            let speed = random.next(in: 0.5...1.6)
            let tint = random.next()
            let x = center.x + cos(angle) * distance
            let y = center.y + sin(angle) * distance
            guard y < size.height, x > 0, x < size.width else { continue }
            let light = 0.35 + 0.65 * (0.5 + 0.5 * sin(time * speed + phase))
            let hex: UInt32 = tint < 0.7 ? 0xFFFFFF : tint < 0.85 ? 0xBFD4FF : 0xFFE0B8
            context.fillCircle(x: x, y: y, radius: radius, color: Color(hex: hex, opacity: light))
            if radius > 2.2 * unit {
                context.glow(x: x, y: y, radius: radius * 6, hex: hex, opacity: 0.28 * light)
            }
        }
    }

    /// One every 14 seconds, each somewhere else.
    private static func drawFallingStar(in context: GraphicsContext, size: SceneSize, time: Double) {
        let number = (time / 14).rounded(.down)
        let progress = (time - number * 14) / 1.1
        guard progress < 1 else { return }
        var random = SeededRandom(seed: UInt64(abs(number)))
        let direction = CGVector(dx: 0.88, dy: 0.47)
        let length = size.width * 0.34
        let head = CGPoint(
            x: size.width * random.next(in: 0.15...0.75) + direction.dx * length * progress,
            y: size.height * random.next(in: 0.08...0.35) + direction.dy * length * progress
        )
        let tail = length * 0.45 * min(progress * 2, 1)
        let end = CGPoint(x: head.x - direction.dx * tail, y: head.y - direction.dy * tail)
        var path = Path()
        path.move(to: head)
        path.addLine(to: end)
        context.stroke(
            path,
            with: .linearGradient(
                Gradient(colors: [.white.opacity(sin(progress * .pi)), .white.opacity(0)]),
                startPoint: head,
                endPoint: end
            ),
            style: StrokeStyle(lineWidth: 3.2 * size.height / 1080, lineCap: .round)
        )
    }
}
