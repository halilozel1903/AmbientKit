import SwiftUI

/// The time in large, thin digits, with the date under it.
///
/// It follows the language and the 12 or 24 hour setting of the device, and takes the foreground style around it.
public struct DigitalClock: View {
    private let size: CGFloat
    private let showsDate: Bool

    @Environment(\.locale) private var locale
    @Environment(\.timeZone) private var timeZone

    /// - Parameters:
    ///   - size: The size of the digits.
    ///   - showsDate: Whether the weekday and the date are under the time.
    public init(size: CGFloat = 220, showsDate: Bool = true) {
        self.size = size
        self.showsDate = showsDate
    }

    public var body: some View {
        ClockTimeline(interval: .minute) { date in
            VStack(spacing: size * 0.02) {
                Text(date, format: timeFormat)
                    .font(.system(size: size, weight: .thin, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(.default, value: date)
                if showsDate {
                    Text(date, format: dateFormat)
                        .font(.system(size: size * 0.19, weight: .medium, design: .rounded))
                        .opacity(0.85)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.3)
            .accessibilityElement(children: .combine)
        }
    }

    /// The hours without AM or PM, which nobody needs from the sofa.
    private var timeFormat: Date.FormatStyle {
        style.hour(.defaultDigits(amPM: .omitted)).minute(.twoDigits)
    }

    private var dateFormat: Date.FormatStyle {
        style.weekday(.wide).day().month(.wide)
    }

    private var style: Date.FormatStyle {
        Date.FormatStyle(locale: locale, timeZone: timeZone)
    }
}
