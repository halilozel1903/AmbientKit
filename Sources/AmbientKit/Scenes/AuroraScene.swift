import SwiftUI

/// Northern lights over dark hills.
public struct AuroraScene: View {
    public init() {}

    public var body: some View {
        ZStack {
            StillLayer { context, size in
                context.fillSky([(0, 0x050B24), (0.55, 0x0C2347), (1, 0x163B5A)], width: size.width, bottom: size.height)
            }
            MovingLayer { context, size, time in
                context.twinklingStars(count: 170, seed: 7, downTo: 0.75, in: size, time: time)
                context.addFilter(.blur(radius: size.height * 0.012))
                context.drawLayer { layer in
                    layer.blendMode = .plusLighter
                    for (index, curtain) in Self.curtains.enumerated() {
                        curtain.draw(in: layer, size: size, index: Double(index), time: time)
                    }
                }
            }
            .blendMode(.plusLighter)
            StillLayer { context, size in
                context.ridge(line: 0.80, height: 0.10, seed: 3, hex: 0x0A2036, in: size)
                context.ridge(line: 0.89, height: 0.07, seed: 12, hex: 0x050F1E, in: size)
            }
        }
        .sceneFrame()
    }

    private static let curtains = [
        Curtain(line: 0.60, height: 0.42, foot: 0x3DF5A6, top: 0x7A5CFF, speed: 0.050, strength: 1.0),
        Curtain(line: 0.50, height: 0.36, foot: 0x2FE0C8, top: 0xC45BFF, speed: -0.036, strength: 0.8),
        Curtain(line: 0.68, height: 0.30, foot: 0x7CFFB2, top: 0x3E8BFF, speed: 0.028, strength: 0.6)
    ]
}

/// One band of light, drawn as many thin columns that each have their own height.
private struct Curtain {
    let line: Double
    let height: Double
    let foot: UInt32
    let top: UInt32
    let speed: Double
    let strength: Double

    func draw(in context: GraphicsContext, size: SceneSize, index: Double, time: Double) {
        let columns = 96
        let width = size.width / Double(columns)
        let moved = time * speed
        for column in 0..<columns {
            let x = Double(column) / Double(columns - 1)
            let curl = sin(x * 5.2 + moved * 3 + index * 2.1) * 0.055 + sin(x * 11.7 - moved * 4 + index) * 0.022
            let bottom = size.height * (line + curl - (x - 0.5) * 0.12 * (index - 1))
            let ray = 0.72 + 0.28 * sin(x * 41 + moved * 9 + sin(x * 13 + index) * 3)
            let sway = 0.5 + 0.5 * sin(x * 6.3 - moved * 5 + index * 1.7)
            let light = strength * 0.62 * (0.42 + 0.58 * sway) * ray
            let start = bottom - size.height * height * (0.55 + 0.45 * ray) * (0.6 + 0.4 * sway)
            let gradient = Gradient(stops: [
                .init(color: Color(hex: top, opacity: 0), location: 0),
                .init(color: Color(hex: top, opacity: light * 0.35), location: 0.45),
                .init(color: Color(hex: foot, opacity: light), location: 0.86),
                .init(color: Color(hex: foot, opacity: 0), location: 1)
            ])
            context.fill(
                Path(CGRect(x: x * size.width - width * 0.75, y: start, width: width * 1.5, height: bottom - start)),
                with: .linearGradient(gradient, startPoint: CGPoint(x: 0, y: start), endPoint: CGPoint(x: 0, y: bottom))
            )
        }
    }
}
