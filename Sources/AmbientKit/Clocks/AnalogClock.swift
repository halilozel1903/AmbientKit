import SwiftUI

/// A round clock with hands. It fills the space it gets.
public struct AnalogClock: View {
    private let accent: Color
    private let showsSeconds: Bool

    @Environment(\.timeZone) private var timeZone
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - accent: The color of the second hand.
    ///   - showsSeconds: Whether there is a second hand.
    public init(accent: Color = .orange, showsSeconds: Bool = true) {
        self.accent = accent
        self.showsSeconds = showsSeconds
    }

    public var body: some View {
        ClockTimeline(interval: interval) { date in
            let hands = ClockHands(date: date, timeZone: timeZone)
            ZStack {
                Dial()
                Hand(length: 0.52, tail: 0, width: 0.032)
                    .rotationEffect(hands.hour)
                Hand(length: 0.80, tail: 0, width: 0.022)
                    .rotationEffect(hands.minute)
                if showsSeconds {
                    Hand(length: 0.88, tail: 0.16, width: 0.008)
                        .fill(accent)
                        .rotationEffect(reduceMotion ? hands.wholeSecond : hands.second)
                    Pin(radius: 0.030).fill(accent)
                } else {
                    Pin(radius: 0.034)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .accessibilityElement()
            .accessibilityLabel(Text(date, style: .time))
        }
    }

    private var interval: ClockInterval {
        guard showsSeconds else { return .minute }
        return reduceMotion ? .second : .continuous
    }
}

/// Where the hands point, clockwise from twelve.
struct ClockHands: Equatable {
    let hour: Angle
    let minute: Angle
    let second: Angle
    /// For a hand that ticks.
    let wholeSecond: Angle

    init(date: Date, timeZone: TimeZone) {
        let sinceMidnight = date.timeIntervalSinceReferenceDate + Double(timeZone.secondsFromGMT(for: date))
        // Degrees from turns, each without the full ones, to keep the numbers small.
        func turn(_ period: Double) -> Angle {
            .degrees((sinceMidnight / period - (sinceMidnight / period).rounded(.down)) * 360)
        }
        hour = turn(12 * 3600)
        minute = turn(3600)
        second = turn(60)
        wholeSecond = .degrees((second.degrees / 6).rounded(.down) * 6)
    }
}

/// Sixty marks, twelve of them larger.
private struct Dial: View {
    var body: some View {
        ZStack {
            Marks(every: 1, length: 0.035, width: 0.006).opacity(0.45)
            Marks(every: 5, length: 0.085, width: 0.016)
        }
    }
}

private struct Marks: Shape {
    let every: Int
    let length: Double
    let width: Double

    func path(in rect: CGRect) -> Path {
        let radius = Double(min(rect.width, rect.height)) / 2
        let mark = Path(
            roundedRect: CGRect(x: -radius * width / 2, y: -radius, width: radius * width, height: radius * length),
            cornerRadius: radius * width / 2
        )
        var path = Path()
        for minute in stride(from: 0, to: 60, by: every) where every > 1 || minute % 5 != 0 {
            path.addPath(mark, transform: CGAffineTransform(rotationAngle: Double(minute) / 60 * 2 * .pi))
        }
        return path.offsetBy(dx: rect.midX, dy: rect.midY)
    }
}

/// A hand that points to twelve. The lengths are parts of the radius.
private struct Hand: Shape {
    let length: Double
    let tail: Double
    let width: Double

    func path(in rect: CGRect) -> Path {
        let radius = Double(min(rect.width, rect.height)) / 2
        let bounds = CGRect(
            x: rect.midX - radius * width / 2,
            y: rect.midY - radius * length,
            width: radius * width,
            height: radius * (length + tail)
        )
        return Path(roundedRect: bounds, cornerRadius: radius * width / 2)
    }
}

/// What holds the hands together.
private struct Pin: Shape {
    let radius: Double

    func path(in rect: CGRect) -> Path {
        let radius = Double(min(rect.width, rect.height)) / 2 * self.radius
        return Path(ellipseIn: CGRect(x: rect.midX - radius, y: rect.midY - radius, width: radius * 2, height: radius * 2))
    }
}
