import Observation

/// Tells when nobody has used the app for a while.
///
/// `ambientMode(after:content:)` has one of its own. Use this class directly to do something else after a pause, such
/// as to hide the controls of a player:
///
/// ```swift
/// @State private var monitor = IdleMonitor(timeout: .seconds(5))
///
/// Controls()
///     .opacity(monitor.isIdle ? 0 : 1)
///     .onRemoteActivity { monitor.reportActivity() }
/// ```
@MainActor
@Observable
public final class IdleMonitor {
    /// Whether the timeout has passed since the last activity.
    public private(set) var isIdle = false

    /// How long nothing has to happen. A new value counts from now.
    public var timeout: Duration {
        didSet { if timeout != oldValue { restart() } }
    }

    /// While paused, the monitor never becomes idle. It starts to count again when this is set back to `false`.
    public var isPaused = false {
        didSet { if isPaused != oldValue { restart() } }
    }

    @ObservationIgnored private let clock: any Clock<Duration>
    @ObservationIgnored private var countdown: Task<Void, Never>?

    /// - Parameters:
    ///   - timeout: How long nothing has to happen.
    ///   - clock: The clock that counts. Tests can pass their own.
    public init(timeout: Duration, clock: any Clock<Duration> = ContinuousClock()) {
        self.timeout = timeout
        self.clock = clock
        restart()
    }

    /// Call this whenever somebody uses the app.
    public func reportActivity() {
        restart()
    }

    private func restart() {
        countdown?.cancel()
        countdown = nil
        if isIdle { isIdle = false }
        guard !isPaused else { return }
        countdown = Task { [weak self, clock, timeout] in
            do {
                try await clock.sleep(for: timeout)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            self?.isIdle = true
        }
    }

    deinit {
        countdown?.cancel()
    }
}
