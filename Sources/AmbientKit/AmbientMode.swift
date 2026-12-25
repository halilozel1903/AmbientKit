import SwiftUI
import UIKit

extension View {
    /// Shows something calm to look at when nobody has used the app for a while.
    ///
    /// Put it on the root of the app. The content fades in over the whole screen, and the first touch of the remote
    /// brings the app back, with the focus where it was. That touch does nothing else.
    ///
    /// ```swift
    /// ContentView()
    ///     .ambientMode(after: .seconds(120)) {
    ///         AuroraScene()
    ///             .overlay { DigitalClock() }
    ///     }
    /// ```
    ///
    /// The screen stays on while the content is up, and the system's own screen saver doesn't start. Until then the
    /// system counts as well, so use a time that is shorter than the one in the settings of the Apple TV.
    ///
    /// - Parameters:
    ///   - timeout: How long nothing has to happen.
    ///   - isEnabled: Pass `false` while a film is playing.
    ///   - content: What to show.
    public func ambientMode(
        after timeout: Duration = .seconds(120),
        isEnabled: Bool = true,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(SelfContainedAmbientMode(timeout: timeout, isEnabled: isEnabled, ambient: content))
    }

    /// Shows something calm to look at when nobody has used the app for a while, or when you say so.
    ///
    /// Works like ``ambientMode(after:isEnabled:content:)``, with a binding that you can set to start right away, from
    /// a button for example.
    ///
    /// - Parameters:
    ///   - isPresented: Whether the content is up. Becomes `true` after the timeout, and `false` when somebody is back.
    ///   - timeout: How long nothing has to happen. Pass `nil` to only start it yourself.
    ///   - isEnabled: Pass `false` while a film is playing.
    ///   - content: What to show.
    public func ambientMode(
        isPresented: Binding<Bool>,
        after timeout: Duration? = .seconds(120),
        isEnabled: Bool = true,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(AmbientMode(isPresented: isPresented, timeout: timeout, isEnabled: isEnabled, ambient: content))
    }
}

private struct SelfContainedAmbientMode<Ambient: View>: ViewModifier {
    let timeout: Duration
    let isEnabled: Bool
    let ambient: () -> Ambient

    @State private var isPresented = false

    func body(content: Content) -> some View {
        content.modifier(AmbientMode(isPresented: $isPresented, timeout: timeout, isEnabled: isEnabled, ambient: ambient))
    }
}

private struct AmbientMode<Ambient: View>: ViewModifier {
    @Binding var isPresented: Bool
    let timeout: Duration?
    let isEnabled: Bool
    let ambient: () -> Ambient

    @Environment(\.scenePhase) private var scenePhase
    @State private var monitor: IdleMonitor
    /// The cover stays a little longer than `isPresented`, for the content to fade out.
    @State private var isCovered = false

    init(isPresented: Binding<Bool>, timeout: Duration?, isEnabled: Bool, ambient: @escaping () -> Ambient) {
        _isPresented = isPresented
        self.timeout = timeout
        self.isEnabled = isEnabled
        self.ambient = ambient
        _monitor = State(initialValue: IdleMonitor(timeout: timeout ?? .seconds(120)))
    }

    private var isCounting: Bool {
        timeout != nil && isEnabled && scenePhase == .active && !isPresented && !isCovered
    }

    func body(content: Content) -> some View {
        content
            .onRemoteActivity {
                if isPresented {
                    isPresented = false
                } else {
                    monitor.reportActivity()
                }
            }
            .fullScreenCover(isPresented: $isCovered) {
                Stage(isVisible: isPresented, wake: { isPresented = false }, content: ambient)
            }
            .onChange(of: isCounting, initial: true) { monitor.isPaused = !isCounting }
            .onChange(of: timeout) { if let timeout { monitor.timeout = timeout } }
            .onChange(of: monitor.isIdle) { if monitor.isIdle { isPresented = true } }
            .task(id: isPresented) { await cover() }
    }

    private func cover() async {
        // The cover comes and goes at once, and its content fades.
        var transaction = Transaction()
        transaction.disablesAnimations = true
        if isPresented {
            withTransaction(transaction) { isCovered = true }
        } else if isCovered {
            try? await Task.sleep(for: Stage<Ambient>.fade)
            guard !Task.isCancelled else { return }
            withTransaction(transaction) { isCovered = false }
        }
    }
}

/// The content on the whole screen. It takes the focus, so that no button of the app gets the press that ends it.
private struct Stage<Content: View>: View {
    static var fade: Duration { .milliseconds(900) }

    let isVisible: Bool
    let wake: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var hasAppeared = false
    @State private var wasIdleTimerDisabled = false

    var body: some View {
        ZStack {
            Color.black
            content()
        }
        .ignoresSafeArea()
        .opacity(isVisible && hasAppeared ? 1 : 0)
        .animation(.easeInOut(duration: 0.8), value: isVisible && hasAppeared)
        .contentShape(.rect)
        #if os(tvOS)
        .focusable()
        .focusEffectDisabled()
        .onMoveCommand { _ in wake() }
        .onExitCommand(perform: wake)
        .onPlayPauseCommand(perform: wake)
        #else
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        #endif
        .onTapGesture(perform: wake)
        .presentationBackground(.clear)
        .onAppear {
            hasAppeared = true
            wasIdleTimerDisabled = UIApplication.shared.isIdleTimerDisabled
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = wasIdleTimerDisabled
        }
        .accessibilityAction(.escape, wake)
    }
}
