import SwiftUI
import Testing
@testable import AmbientKit

struct SeededRandomTests {
    @Test func isTheSameEveryTime() {
        var first = SeededRandom(seed: 7)
        var second = SeededRandom(seed: 7)
        var other = SeededRandom(seed: 8)
        let numbers = (0..<100).map { _ in first.next() }
        #expect(numbers == (0..<100).map { _ in second.next() })
        #expect(numbers != (0..<100).map { _ in other.next() })
    }

    @Test func staysInItsRange() {
        var random = SeededRandom(seed: 1)
        for _ in 0..<1_000 {
            let number = random.next(in: -2...3)
            #expect(number >= -2 && number <= 3)
        }
    }
}

struct SkyTests {
    @Test(arguments: [
        (0, OceanScene.Sky.night), (4, .night), (5, .sunset), (7, .day), (12, .day), (17, .day), (18, .sunset), (20, .night)
    ])
    func followsTheHour(hour: Int, expected: OceanScene.Sky) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let date = Date(timeIntervalSinceReferenceDate: Double(hour) * 3_600)
        #expect(OceanScene.Sky(at: date, calendar: calendar) == expected)
    }
}

struct BurnInProtectionTests {
    @Test func staysCloseAndMovesSlowly() {
        for step in 0..<2_000 {
            let time = Double(step) * 30
            let now = BurnInProtection.offset(at: time, distance: 24)
            let next = BurnInProtection.offset(at: time + 30, distance: 24)
            #expect(abs(now.width) <= 24 && abs(now.height) <= 24)
            // Less than a sixth of a point per second.
            #expect(hypot(next.width - now.width, next.height - now.height) < 6)
        }
    }
}

@MainActor
struct RenderingTests {
    /// Every scene has to draw something: more than one color, and nothing left transparent.
    @Test(arguments: 0..<8)
    func scenesFillTheScreen(index: Int) throws {
        let scenes: [AnyView] = [
            AnyView(AuroraScene()), AnyView(StarsScene()), AnyView(RainScene()), AnyView(SnowScene()), AnyView(FirefliesScene()),
            AnyView(OceanScene(sky: .day)), AnyView(OceanScene(sky: .sunset)), AnyView(OceanScene(sky: .night))
        ]
        let pixels = try draw( scenes[index].frame(width: 320, height: 180))
        #expect(pixels.colors.count > 50)
        #expect(pixels.smallestAlpha == 255)
    }

    @Test func clocksDrawTheTime() throws {
        let morning = try draw( clock(at: 9 * 3_600))
        let evening = try draw( clock(at: 21 * 3_600 + 40 * 60))
        #expect(morning.bytes != evening.bytes)
    }

    private func clock(at second: Double) -> some View {
        AnalogClock()
            .frame(width: 200, height: 200)
            .environment(\.clockDate, Date(timeIntervalSinceReferenceDate: second))
    }

    /// Draws a view. The renderer gives up when a busy machine takes too long, and then the picture is empty, so this tries
    /// a few times.
    private func draw(_ view: some View) throws -> Pixels {
        var pixels: Pixels
        var attempts = 0
        repeat {
            let renderer = ImageRenderer(content: view)
            renderer.scale = 1
            pixels = try Pixels(try #require(renderer.cgImage))
            attempts += 1
        } while pixels.isEmpty && attempts < 5
        return pixels
    }
}

private struct Pixels {
    let bytes: [UInt8]

    init(_ image: CGImage) throws {
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = try #require(CGContext(
            data: &bytes,
            width: image.width,
            height: image.height,
            bitsPerComponent: 8,
            bytesPerRow: image.width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        self.bytes = bytes
    }

    var colors: Set<UInt32> {
        Set(stride(from: 0, to: bytes.count, by: 4).map { index in
            UInt32(bytes[index]) << 16 | UInt32(bytes[index + 1]) << 8 | UInt32(bytes[index + 2])
        })
    }

    var isEmpty: Bool { bytes.allSatisfy { $0 == 0 } }

    var smallestAlpha: UInt8 {
        stride(from: 3, to: bytes.count, by: 4).map { bytes[$0] }.min() ?? 0
    }
}
