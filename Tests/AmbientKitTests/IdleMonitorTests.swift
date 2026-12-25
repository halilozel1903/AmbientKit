import Foundation
import Testing
@testable import AmbientKit

@MainActor
struct IdleMonitorTests {
    private let clock = ManualClock()

    @Test func becomesIdleAfterTheTimeout() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        await clock.advance(by: .seconds(59))
        #expect(await staysAwake(monitor))
        await clock.advance(by: .seconds(1))
        #expect(await becomesIdle(monitor))
    }

    @Test func activityStartsTheCountAgain() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        await clock.advance(by: .seconds(50))
        monitor.reportActivity()
        await clock.advance(by: .seconds(50))
        #expect(await staysAwake(monitor))
        await clock.advance(by: .seconds(10))
        #expect(await becomesIdle(monitor))
    }

    @Test func activityEndsTheIdleTime() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        await clock.advance(by: .seconds(60))
        #expect(await becomesIdle(monitor))
        monitor.reportActivity()
        #expect(await staysAwake(monitor))
        await clock.advance(by: .seconds(60))
        #expect(await becomesIdle(monitor))
    }

    @Test func neverBecomesIdleWhilePaused() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        monitor.isPaused = true
        await clock.advance(by: .seconds(600), sleepers: 0)
        #expect(await staysAwake(monitor))
        monitor.isPaused = false
        await clock.advance(by: .seconds(59))
        #expect(await staysAwake(monitor))
        await clock.advance(by: .seconds(1))
        #expect(await becomesIdle(monitor))
    }

    @Test func aNewTimeoutCountsFromNow() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        await clock.advance(by: .seconds(50))
        monitor.timeout = .seconds(20)
        await clock.advance(by: .seconds(19))
        #expect(await staysAwake(monitor))
        await clock.advance(by: .seconds(1))
        #expect(await becomesIdle(monitor))
    }

    /// The monitor hears about the time a moment after the clock has moved.
    private func becomesIdle(_ monitor: IdleMonitor) async -> Bool {
        for _ in 0..<1_000 where !monitor.isIdle {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return monitor.isIdle
    }

    /// Gives a monitor that is wrong the time to show it.
    private func staysAwake(_ monitor: IdleMonitor) async -> Bool {
        try? await Task.sleep(for: .milliseconds(100))
        return !monitor.isIdle
    }
}
