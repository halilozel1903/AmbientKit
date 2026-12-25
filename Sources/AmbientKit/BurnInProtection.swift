import SwiftUI

extension View {
    /// Moves the view around a little, so slowly that nobody notices, to keep it from burning into the screen.
    ///
    /// Use it on what stays in one place for hours, like a clock. The scenes and the photos don't need it.
    ///
    /// - Parameters:
    ///   - distance: How far the view moves from its place, at most.
    ///   - isEnabled: Pass `false` to leave the view where it is.
    public func burnInProtection(distance: CGFloat = 24, isEnabled: Bool = true) -> some View {
        modifier(BurnInProtection(distance: distance, isEnabled: isEnabled))
    }
}

struct BurnInProtection: ViewModifier {
    let distance: CGFloat
    let isEnabled: Bool

    func body(content: Content) -> some View {
        TimelineView(.periodic(from: .now, by: 30)) { timeline in
            let offset = isEnabled ? Self.offset(at: timeline.date.timeIntervalSinceReferenceDate, distance: distance) : .zero
            content
                .offset(offset)
                // Slower than the eye can see: a few points in half a minute.
                .animation(.linear(duration: 30), value: offset)
        }
    }

    /// Two periods that don't share a multiple for hours, so the path doesn't repeat itself soon.
    static func offset(at time: TimeInterval, distance: CGFloat) -> CGSize {
        CGSize(width: distance * sin(time * 2 * .pi / 1_020), height: distance * cos(time * 2 * .pi / 1_380))
    }
}
