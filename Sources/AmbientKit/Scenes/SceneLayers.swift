import SwiftUI

/// The size of the screen in plain numbers, which is what the scenes calculate with.
struct SceneSize {
    let width: Double
    let height: Double

    init(_ size: CGSize) {
        width = size.width
        height = size.height
    }
}

extension EnvironmentValues {
    /// Whether the scenes stand still. Use it for small previews, of which only the one in focus should move.
    @Entry public var isScenePaused = false
}

/// A part of a scene that doesn't move. It is drawn once.
struct StillLayer: View {
    let draw: (inout GraphicsContext, SceneSize) -> Void

    var body: some View {
        Canvas { context, size in
            draw(&context, SceneSize(size))
        }
    }
}

/// A part of a scene that moves. It only depends on the time, and stands still when Reduce Motion is on.
struct MovingLayer: View {
    let draw: (inout GraphicsContext, SceneSize, Double) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isScenePaused) private var isPaused

    var body: some View {
        // Nothing in the scenes is fast enough to need more than 30 frames per second.
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion || isPaused)) { timeline in
            Canvas { context, size in
                draw(&context, SceneSize(size), timeline.date.timeIntervalSinceReferenceDate)
            }
        }
    }
}

extension View {
    /// What all scenes have in common: they fill the screen and mean nothing to VoiceOver.
    func sceneFrame() -> some View {
        compositingGroup()
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}
