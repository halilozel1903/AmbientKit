import SwiftUI

/// Snow over the mountains, at the end of a winter day.
public struct SnowScene: View {
    public init() {}

    public var body: some View {
        ZStack {
            StillLayer { context, size in
                context.fillSky(
                    [(0, 0x27406E), (0.45, 0x7C7FB4), (0.72, 0xF0B7A6), (1, 0xF6D9C8)],
                    width: size.width,
                    bottom: size.height
                )
                context.glow(x: size.width * 0.7, y: size.height * 0.66, radius: size.height * 0.5, hex: 0xFFE9C9, opacity: 0.75)
                context.ridge(line: 0.62, height: 0.16, seed: 8, hex: 0x8E8FBC, in: size)
                context.ridge(line: 0.72, height: 0.10, seed: 15, hex: 0xB9B9DA, in: size)
                context.trees(line: 0.80, count: 70, height: 0.085, hex: 0x51618F, in: size)
                context.ridge(line: 0.82, height: 0.05, seed: 23, hex: 0xDDE3F4, in: size)
                context.trees(line: 0.93, count: 26, height: 0.22, hex: 0x2B3F6B, clearing: 0.35, in: size)
                context.ridge(line: 0.90, height: 0.05, seed: 40, hex: 0xF4F7FF, in: size)
            }
            MovingLayer { context, size, time in
                Self.drawFlakes(in: context, size: size, time: time)
            }
        }
        .sceneFrame()
    }

    private static func drawFlakes(in context: GraphicsContext, size: SceneSize, time: Double) {
        let unit = size.height / 1080
        var random = SeededRandom(seed: 2)
        for _ in 0..<240 {
            // Near flakes are larger, brighter and faster, and there are fewer of them.
            let near = pow(random.next(), 1.6)
            let start = random.next()
            let fall = fraction(random.next() + time * mix(0.028, 0.085, near))
            let swing = random.next(in: 0.2...0.7)
            let phase = random.next() * 2 * .pi
            let sway = sin(time * swing + phase) * 0.012 * (1 + near)
            let x = (fraction(start + sway + time * 0.004 * (1 + near * 2)) * 1.04 - 0.02) * size.width
            let y = mix(-0.05, 1.05, fall) * size.height
            let radius = mix(1.4, 7.5, near) * unit
            if near > 0.7 {
                context.glow(x: x, y: y, radius: radius * 1.7, hex: 0xFFFFFF, opacity: 0.85, core: 0.55)
            } else {
                context.fillCircle(x: x, y: y, radius: radius, color: .white.opacity(mix(0.55, 0.92, near)))
            }
        }
    }
}
