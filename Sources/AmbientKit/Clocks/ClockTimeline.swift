import SwiftUI

extension EnvironmentValues {
    /// A fixed time for the clocks to show, for previews and tests. They show the current time without one.
    @Entry public var clockDate: Date?
}

/// How often a clock has to be drawn.
enum ClockInterval {
    case minute, second
    /// As smooth as the screen allows.
    case continuous
}

/// Draws a clock again when its time changes.
struct ClockTimeline<Content: View>: View {
    let interval: ClockInterval
    @ViewBuilder let content: (Date) -> Content

    @Environment(\.clockDate) private var clockDate

    var body: some View {
        if let clockDate {
            content(clockDate)
        } else {
            switch interval {
            case .minute:
                TimelineView(.everyMinute) { content($0.date) }
            case .second:
                TimelineView(.periodic(from: Self.lastFullSecond, by: 1)) { content($0.date) }
            case .continuous:
                TimelineView(.animation) { content($0.date) }
            }
        }
    }

    /// Ticks when the second changes, not some time in between.
    private static var lastFullSecond: Date {
        Date(timeIntervalSinceReferenceDate: Date.now.timeIntervalSinceReferenceDate.rounded(.down))
    }
}
