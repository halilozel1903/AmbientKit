import SwiftUI

/// The time on cards that flip over, like the boards in an old train station.
public struct FlipClock: View {
    private let size: CGFloat
    private let showsSeconds: Bool
    private let card: Color
    private let digits: Color

    @Environment(\.locale) private var locale
    @Environment(\.timeZone) private var timeZone

    /// - Parameters:
    ///   - size: The height of a card.
    ///   - showsSeconds: Whether the seconds have cards as well.
    ///   - card: The color of the cards.
    ///   - digits: The color of the digits.
    public init(
        size: CGFloat = 320,
        showsSeconds: Bool = false,
        card: Color = Color(white: 0.11),
        digits: Color = Color(white: 0.95)
    ) {
        self.size = size
        self.showsSeconds = showsSeconds
        self.card = card
        self.digits = digits
    }

    public var body: some View {
        ClockTimeline(interval: showsSeconds ? .second : .minute) { date in
            let time = ClockDigits(date: date, locale: locale, timeZone: timeZone)
            HStack(spacing: size * 0.16) {
                pair(time.hour)
                pair(time.minute)
                if showsSeconds { pair(time.second) }
            }
            .accessibilityElement()
            .accessibilityLabel(Text(date, style: .time))
        }
        // Digits go from left to right in every language.
        .environment(\.layoutDirection, .leftToRight)
    }

    private func pair(_ text: String) -> some View {
        HStack(spacing: size * 0.035) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, digit in
                FlipCard(digit: digit, size: size, card: card, color: digits)
            }
        }
    }
}

/// The time as pairs of digits.
struct ClockDigits: Equatable {
    let hour: String
    let minute: String
    let second: String

    init(date: Date, locale: Locale, timeZone: TimeZone) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.hour, .minute, .second], from: date)
        var hour = parts.hour ?? 0
        switch locale.hourCycle {
        case .oneToTwelve: hour = hour % 12 == 0 ? 12 : hour % 12
        case .zeroToEleven: hour %= 12
        case .oneToTwentyFour: hour = hour == 0 ? 24 : hour
        case .zeroToTwentyThree: break
        @unknown default: break
        }
        self.hour = Self.pair(hour)
        minute = Self.pair(parts.minute ?? 0)
        second = Self.pair(parts.second ?? 0)
    }

    private static func pair(_ number: Int) -> String {
        number < 10 ? "0\(number)" : "\(number)"
    }
}

/// One digit. When it changes, the upper half of the old one falls over the lower half and shows the new one on its back.
private struct FlipCard: View {
    let digit: Character
    let size: CGFloat
    let card: Color
    let color: Color

    @State private var old: Character
    @State private var new: Character
    /// From 0, where the old digit is up, to 1.
    @State private var turn = 1.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(digit: Character, size: CGFloat, card: Color, color: Color) {
        self.digit = digit
        self.size = size
        self.card = card
        self.color = color
        _old = State(initialValue: digit)
        _new = State(initialValue: digit)
    }

    var body: some View {
        FlipFaces(old: old, new: new, turn: turn, size: size, card: card, color: color)
            .onChange(of: digit) {
                old = new
                new = digit
                guard !reduceMotion else { return }
                turn = 0
                withAnimation(.easeIn(duration: 0.55)) { turn = 1 }
            }
    }
}

private struct FlipFaces: View, Animatable {
    let old: Character
    let new: Character
    var turn: Double
    let size: CGFloat
    let card: Color
    let color: Color

    nonisolated var animatableData: Double {
        get { turn }
        set { turn = newValue }
    }

    var body: some View {
        ZStack {
            half(new, isTop: true)
            half(turn < 1 ? old : new, isTop: false)
            if turn < 0.5 {
                half(old, isTop: true)
                    .overlay { shade(turn).mask { halfShape(isTop: true) } }
                    .rotation3DEffect(.degrees(-180 * turn), axis: (1, 0, 0), anchor: .center, perspective: 0.35)
            } else if turn < 1 {
                half(new, isTop: false)
                    .overlay { shade(1 - turn).mask { halfShape(isTop: false) } }
                    .rotation3DEffect(.degrees(180 * (1 - turn)), axis: (1, 0, 0), anchor: .center, perspective: 0.35)
            }
        }
        .frame(width: size * 0.68, height: size)
    }

    private func half(_ digit: Character, isTop: Bool) -> some View {
        RoundedRectangle(cornerRadius: size * 0.08)
            .fill(card)
            .overlay {
                // The lower half catches a little more light.
                Color.white.opacity(isTop ? 0 : 0.035)
                    .clipShape(.rect(cornerRadius: size * 0.08))
            }
            .overlay {
                Text(String(digit))
                    .font(.system(size: size * 0.80, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(color)
                    .fixedSize()
            }
            .mask { halfShape(isTop: isTop) }
    }

    /// One half of a card, with a gap where the hinge is.
    private func halfShape(isTop: Bool) -> some View {
        VStack(spacing: size * 0.012) {
            Rectangle().opacity(isTop ? 1 : 0)
            Rectangle().opacity(isTop ? 0 : 1)
        }
    }

    private func shade(_ amount: Double) -> some View {
        Color.black.opacity(amount).clipShape(.rect(cornerRadius: size * 0.08))
    }
}
