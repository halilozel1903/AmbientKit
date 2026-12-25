import SwiftUI
import UIKit
import UIKit.UIGestureRecognizerSubclass

extension View {
    /// Calls `action` whenever somebody uses the remote, a keyboard, a game controller or the touchscreen, anywhere in
    /// the window.
    ///
    /// The view doesn't have to be in focus, and nothing is taken away from the views that are: the event goes on to
    /// them as always.
    public func onRemoteActivity(perform action: @escaping @MainActor () -> Void) -> some View {
        background {
            ActivityDetector(action: action)
                .accessibilityHidden(true)
        }
    }
}

private struct ActivityDetector: UIViewRepresentable {
    let action: @MainActor () -> Void

    func makeUIView(context: Context) -> DetectorView {
        DetectorView(action: action)
    }

    func updateUIView(_ view: DetectorView, context: Context) {
        view.recognizer.onActivity = action
    }
}

/// An empty view that keeps a recognizer on the window it is in.
final class DetectorView: UIView {
    let recognizer: ActivityRecognizer

    init(action: @escaping @MainActor () -> Void) {
        recognizer = ActivityRecognizer(onActivity: action)
        super.init(frame: .zero)
        isUserInteractionEnabled = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not available")
    }

    override func willMove(toWindow newWindow: UIWindow?) {
        super.willMove(toWindow: newWindow)
        recognizer.view?.removeGestureRecognizer(recognizer)
        newWindow?.addGestureRecognizer(recognizer)
    }
}

/// Sees every touch and every press of a button, and never recognizes anything, so nobody else misses out.
final class ActivityRecognizer: UIGestureRecognizer, UIGestureRecognizerDelegate {
    var onActivity: @MainActor () -> Void

    init(onActivity: @escaping @MainActor () -> Void) {
        self.onActivity = onActivity
        super.init(target: nil, action: nil)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
        allowedTouchTypes = [UITouch.TouchType.direct, .indirect, .pencil, .indirectPointer].map { NSNumber(value: $0.rawValue) }
        var presses: [UIPress.PressType] = [.upArrow, .downArrow, .leftArrow, .rightArrow, .select, .menu, .playPause]
        #if os(tvOS)
        presses += [.pageUp, .pageDown]
        #endif
        allowedPressTypes = presses.map { NSNumber(value: $0.rawValue) }
        delegate = self
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        onActivity()
        state = .failed
    }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent) {
        onActivity()
        state = .failed
    }

    func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        true
    }
}
