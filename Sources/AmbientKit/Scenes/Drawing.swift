import SwiftUI

func mix(_ from: Double, _ to: Double, _ amount: Double) -> Double {
    from + (to - from) * amount
}

/// The part behind the decimal point, from 0 to 1 for negative numbers too.
func fraction(_ value: Double) -> Double {
    value - value.rounded(.down)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// The colors of a gradient from top to bottom, each with its place from 0 to 1.
typealias SkyStops = [(place: Double, hex: UInt32)]

extension GraphicsContext {
    /// Fills the full width with a gradient from `top` to `bottom`.
    ///
    /// - Parameter spill: How far the last color goes on below `bottom`. Keeps the background from shining through where
    ///   another area starts between two pixels.
    func fillSky(_ stops: SkyStops, width: Double, top: Double = 0, bottom: Double, spill: Double = 0) {
        let gradient = Gradient(stops: stops.map { Gradient.Stop(color: Color(hex: $0.hex), location: $0.place) })
        fill(
            Path(CGRect(x: 0, y: top, width: width, height: bottom - top + spill)),
            with: .linearGradient(gradient, startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: bottom))
        )
    }

    func fillCircle(x: Double, y: Double, radius: Double, color: Color) {
        fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: .color(color))
    }

    /// A round light that gets weaker toward its edge.
    ///
    /// - Parameter core: Where the light has dropped to half, from 0 to 1. Evenly without one.
    func glow(x: Double, y: Double, radius: Double, hex: UInt32, opacity: Double, core: Double? = nil) {
        var stops = [Gradient.Stop(color: Color(hex: hex, opacity: opacity), location: 0)]
        if let core {
            stops.append(Gradient.Stop(color: Color(hex: hex, opacity: opacity / 2), location: core))
        }
        stops.append(Gradient.Stop(color: Color(hex: hex, opacity: 0), location: 1))
        fill(
            Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
            with: .radialGradient(Gradient(stops: stops), center: CGPoint(x: x, y: y), startRadius: 0, endRadius: radius)
        )
    }

    /// Stars that twinkle in the upper part of the sky, and get weaker toward the horizon.
    func twinklingStars(count: Int, seed: UInt64, downTo end: Double, in size: SceneSize, time: Double) {
        var random = SeededRandom(seed: seed)
        let unit = size.height / 1080
        for _ in 0..<count {
            let x = random.next() * size.width
            let height = random.next()
            let radius = random.next(in: 0.7...2.4) * unit
            let phase = random.next() * 2 * .pi
            let speed = random.next(in: 0.4...1.3)
            let light = 0.35 + 0.65 * (0.5 + 0.5 * sin(time * speed + phase))
            fillCircle(x: x, y: height * size.height * end, radius: radius, color: .white.opacity(light * (1 - 0.7 * height)))
        }
    }

    /// The outline of hills, filled down to the bottom.
    ///
    /// - Parameters:
    ///   - line: The height of the horizon, from 0 at the top to 1.
    ///   - height: How far the hills reach over and under it.
    func ridge(line: Double, height: Double, seed: UInt64, hex: UInt32, in size: SceneSize) {
        var random = SeededRandom(seed: seed)
        let waves = (0..<5).map { index in
            let place = Double(index)
            return (
                frequency: random.next(in: 1.2...2.2) * (place + 1) * 1.3 * .pi,
                phase: random.next() * 2 * .pi,
                weight: 1 / (place * 1.4 + 1)
            )
        }
        var path = Path()
        path.move(to: CGPoint(x: 0, y: size.height))
        for step in 0...120 {
            let x = Double(step) / 120
            let y = waves.reduce(0.0) { $0 + sin(x * $1.frequency + $1.phase) * $1.weight }
            path.addLine(to: CGPoint(x: x * size.width, y: size.height * (line - height * y * 0.5)))
        }
        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.closeSubpath()
        fill(path, with: .color(Color(hex: hex)))
    }

    /// A row of fir trees.
    ///
    /// - Parameters:
    ///   - line: The ground they stand on, from 0 at the top to 1. It is filled down to the bottom without a clearing.
    ///   - height: The height of the tallest, as a part of the screen.
    ///   - clearing: The half width of a gap in the middle, from 0 to 1.
    func trees(line: Double, count: Int, height: Double, hex: UInt32, clearing: Double = 0, in size: SceneSize) {
        var random = SeededRandom(seed: UInt64(count * 13))
        var path = Path()
        if clearing == 0 {
            path.addRect(CGRect(x: 0, y: size.height * line, width: size.width, height: size.height * (1 - line)))
        }
        for index in 0..<count {
            let place = (Double(index) + random.next()) / Double(count)
            let tall = size.height * height * random.next(in: 0.55...1)
            if clearing > 0, abs(place - 0.5) < clearing * (0.6 + 0.4 * random.next()) { continue }
            let x = place * size.width
            let foot = size.height * (line + 0.004) + tall * 0.055
            for tier in 0..<4 {
                let step = Double(tier) / 4
                let top = foot - tall * (1 - step * 0.78)
                let half = tall * 0.18 * (0.34 + 0.66 * (step + 0.25))
                path.move(to: CGPoint(x: x, y: top))
                path.addLine(to: CGPoint(x: x + half, y: top + tall * 0.36))
                path.addLine(to: CGPoint(x: x - half, y: top + tall * 0.36))
                path.closeSubpath()
            }
        }
        fill(path, with: .color(Color(hex: hex)))
    }
}
