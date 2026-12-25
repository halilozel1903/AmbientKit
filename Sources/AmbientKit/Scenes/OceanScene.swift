import SwiftUI

/// The sea, with the sun or the moon over it.
public struct OceanScene: View {
    /// The light over the sea.
    public enum Sky: Sendable, CaseIterable {
        case day, sunset, night

        /// The one that fits the time: night from eight in the evening to five, sunset for two hours before and after it,
        /// and day in between.
        public init(at date: Date, calendar: Calendar = .current) {
            switch calendar.component(.hour, from: date) {
            case 7..<18: self = .day
            case 5..<7, 18..<20: self = .sunset
            default: self = .night
            }
        }
    }

    private let sky: Sky?

    /// - Parameter sky: The light over the sea. Follows the time of the day without one.
    public init(sky: Sky? = nil) {
        self.sky = sky
    }

    public var body: some View {
        if let sky {
            OceanView(palette: sky.palette)
        } else {
            TimelineView(.everyMinute) { timeline in
                OceanView(palette: Sky(at: timeline.date).palette)
            }
        }
    }
}

private struct OceanView: View {
    let palette: Palette

    private static let horizon = 0.56

    var body: some View {
        ZStack {
            StillLayer { context, size in
                let horizon = size.height * Self.horizon
                context.fillSky(palette.sky, width: size.width, bottom: horizon, spill: 2)
                context.fillSky(palette.sea, width: size.width, top: horizon, bottom: size.height)
            }
            MovingLayer { context, size, time in
                if palette.hasStars {
                    context.twinklingStars(count: 120, seed: 18, downTo: 0.5, in: size, time: time)
                }
                drawSun(in: context, size: size)
                drawClouds(in: context, size: size, time: time)
            }
            // What is under the horizon belongs to the sea.
            .mask(alignment: .top) {
                GeometryReader { geometry in
                    Rectangle().frame(height: geometry.size.height * Self.horizon)
                }
            }
            MovingLayer { context, size, time in
                drawGlitter(in: context, size: size, time: time)
                drawWaves(in: context, size: size, time: time)
            }
        }
        .sceneFrame()
    }

    private func drawSun(in context: GraphicsContext, size: SceneSize) {
        let x = size.width * 0.62
        let y = size.height * (Self.horizon - palette.sunHeight)
        context.glow(x: x, y: y, radius: size.height * 0.62, hex: palette.glow, opacity: 0.55)
        context.glow(x: x, y: y, radius: size.height * 0.26, hex: palette.glow, opacity: 0.6)
        context.fillCircle(x: x, y: y, radius: size.height * palette.sunRadius, color: Color(hex: palette.sun))
    }

    private func drawClouds(in context: GraphicsContext, size: SceneSize, time: Double) {
        var random = SeededRandom(seed: 6)
        for _ in 0..<9 {
            let y = size.height * random.next(in: 0.10...0.44)
            let width = size.width * random.next(in: 0.14...0.34)
            let start = random.next()
            let x = (fraction(start + time * random.next(in: 0.0006...0.0016)) * 1.5 - 0.25) * size.width
            let height = size.height * random.next(in: 0.006...0.017)
            for row in 0..<4 {
                let shift = random.next(in: -0.4...0.4) * width
                let length = random.next(in: 0.3...0.75) * width
                let bar = CGRect(x: x + shift - length / 2, y: y + Double(row) * height * 1.25, width: length, height: height)
                context.fill(Path(roundedRect: bar, cornerRadius: height / 2), with: .color(Color(hex: palette.cloud, opacity: 0.30)))
            }
        }
    }

    /// The light on the water, wider toward the front.
    private func drawGlitter(in context: GraphicsContext, size: SceneSize, time: Double) {
        let unit = size.height / 1080
        let horizon = size.height * Self.horizon
        var random = SeededRandom(seed: 14)
        for _ in 0..<120 {
            let near = pow(random.next(), 1.5)
            let beside = (random.next() + random.next() - 1) * size.width * mix(0.03, 0.17, near)
            let width = size.width * mix(0.012, 0.06, near) * random.next(in: 0.5...1.2)
            let phase = random.next() * 2 * .pi
            let speed = random.next(in: 0.5...1.4)
            let light = max(0, sin(time * speed + phase)) * mix(0.75, 0.4, near)
            let height = mix(1.6, 6, near) * unit
            let bar = CGRect(
                x: size.width * 0.62 + beside + sin(time * 0.4 + phase) * 6 * unit - width / 2,
                y: horizon + near * (size.height - horizon) * 0.98 + 2 * unit,
                width: width,
                height: height
            )
            context.fill(Path(roundedRect: bar, cornerRadius: height / 2), with: .color(Color(hex: palette.glint, opacity: light)))
        }
    }

    private func drawWaves(in context: GraphicsContext, size: SceneSize, time: Double) {
        let horizon = size.height * Self.horizon
        for index in 1...5 {
            let near = Double(index) / 5
            let shift = Double(index - 1)
            let line = horizon + (size.height - horizon) * (0.12 + 0.8 * pow(near, 1.35))
            let height = size.height * mix(0.003, 0.020, near)
            var path = Path()
            path.move(to: CGPoint(x: 0, y: size.height))
            for step in 0...90 {
                let x = Double(step) / 90
                let long = sin(x * mix(26, 8, near) + time * mix(0.35, 0.6, near) + shift * 1.9)
                let short = sin(x * mix(47, 17, near) - time * mix(0.5, 0.8, near) + shift)
                path.addLine(to: CGPoint(x: x * size.width, y: line + height * (long + 0.45 * short)))
            }
            path.addLine(to: CGPoint(x: size.width, y: size.height))
            path.closeSubpath()
            context.fill(
                path,
                with: .linearGradient(
                    Gradient(colors: [Color(hex: palette.wave, opacity: 0.42), Color(hex: palette.wave, opacity: 0)]),
                    startPoint: CGPoint(x: 0, y: line - height * 1.5),
                    endPoint: CGPoint(x: 0, y: line + size.height * 0.2)
                )
            )
        }
    }
}

private struct Palette {
    let sky: SkyStops
    var hasStars = false
    let glow: UInt32
    let sun: UInt32
    /// Over the horizon, as a part of the height of the screen.
    let sunHeight: Double
    let sunRadius: Double
    let cloud: UInt32
    let sea: SkyStops
    let glint: UInt32
    let wave: UInt32
}

extension OceanScene.Sky {
    fileprivate var palette: Palette {
        switch self {
        case .day:
            Palette(
                sky: [(0, 0x3E8EDB), (1, 0xCDE9F7)], glow: 0xFFF6D6, sun: 0xFFFDF0, sunHeight: 0.36, sunRadius: 0.045,
                cloud: 0xFFFFFF, sea: [(0, 0x5FB4D8), (1, 0x12557F)], glint: 0xFFFFFF, wave: 0x1C74A3
            )
        case .sunset:
            Palette(
                sky: [(0, 0x2B2A62), (0.45, 0xB1517E), (0.8, 0xFF8E5E), (1, 0xFFD08A)], glow: 0xFFC27A, sun: 0xFFF0CF,
                sunHeight: 0.055, sunRadius: 0.075, cloud: 0x7A3B6B,
                sea: [(0, 0xE98A6A), (0.35, 0x8C4C78), (1, 0x231F4D)], glint: 0xFFE3B0, wave: 0x40306A
            )
        case .night:
            Palette(
                sky: [(0, 0x050A20), (1, 0x1D3561)], hasStars: true, glow: 0xAFC8FF, sun: 0xF4F7FF, sunHeight: 0.34,
                sunRadius: 0.05, cloud: 0x33507F, sea: [(0, 0x24406E), (1, 0x060D22)], glint: 0xDCE8FF, wave: 0x0C1A3B
            )
        }
    }
}
