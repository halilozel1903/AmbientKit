import SwiftUI

/// Fireflies in a clearing, under a full moon.
public struct FirefliesScene: View {
    public init() {}

    public var body: some View {
        ZStack {
            StillLayer { context, size in
                context.fillSky([(0, 0x0B1F33), (0.5, 0x174A52), (1, 0x2C6B4F)], width: size.width, bottom: size.height)
                let moon = CGPoint(x: size.width * 0.26, y: size.height * 0.24)
                context.glow(x: moon.x, y: moon.y, radius: size.height * 0.42, hex: 0xFFF3C4, opacity: 0.32)
                context.fillCircle(x: moon.x, y: moon.y, radius: size.height * 0.055, color: Color(hex: 0xFFF6D8))
                context.trees(line: 0.66, count: 52, height: 0.17, hex: 0x184650, in: size)
                context.trees(line: 0.80, count: 30, height: 0.30, hex: 0x0F3238, in: size)
                context.ridge(line: 0.86, height: 0.05, seed: 61, hex: 0x0B2629, in: size)
            }
            MovingLayer { context, size, time in
                Self.drawGrass(in: context, size: size, time: time)
            }
            MovingLayer { context, size, time in
                context.blendMode = .plusLighter
                Self.drawFireflies(in: context, size: size, time: time)
            }
            .blendMode(.plusLighter)
        }
        .sceneFrame()
    }

    private static func drawGrass(in context: GraphicsContext, size: SceneSize, time: Double) {
        var random = SeededRandom(seed: 33)
        var path = Path(CGRect(x: 0, y: size.height * 0.95, width: size.width, height: size.height * 0.05))
        let half = size.height * 0.0055
        for _ in 0..<340 {
            let x = random.next() * size.width
            let height = size.height * random.next(in: 0.05...0.15)
            let lean = random.next(in: -0.3...0.3) + sin(time * 0.7 + x / size.width * 9) * 0.10
            let tip = CGPoint(x: x + lean * height, y: size.height - height)
            let bend = CGPoint(x: x + lean * height * 0.2, y: size.height - height * 0.6)
            path.move(to: CGPoint(x: x - half, y: size.height))
            path.addQuadCurve(to: tip, control: CGPoint(x: bend.x - half * 0.4, y: bend.y))
            path.addQuadCurve(to: CGPoint(x: x + half, y: size.height), control: CGPoint(x: bend.x + half, y: bend.y))
        }
        context.fill(path, with: .color(Color(hex: 0x06181A)))
    }

    private static func drawFireflies(in context: GraphicsContext, size: SceneSize, time: Double) {
        let unit = size.height / 1080
        var random = SeededRandom(seed: 50)
        for _ in 0..<46 {
            let home = CGPoint(x: random.next(), y: random.next(in: 0.45...0.95))
            let scale = random.next(in: 0.5...1.3)
            let first = random.next() * 2 * .pi
            let second = random.next() * 2 * .pi
            let speed = random.next(in: 0.12...0.3)
            let blink = random.next(in: 0.5...1.1)
            let x = (home.x + 0.05 * sin(time * speed + first) + 0.02 * sin(time * speed * 2.3 + second)) * size.width
            let y = (home.y + 0.045 * sin(time * speed * 1.3 + second) + 0.02 * cos(time * speed * 2.1 + first)) * size.height
            let light = pow(0.5 + 0.5 * sin(time * blink + first), 2.2)
            context.glow(x: x, y: y, radius: size.height * 0.030 * scale, hex: 0xE9FF70, opacity: 0.10 + 0.75 * light, core: 0.18)
            context.fillCircle(x: x, y: y, radius: 2.6 * scale * unit, color: Color(hex: 0xFFFFD0, opacity: 0.25 + 0.75 * light))
        }
    }
}
