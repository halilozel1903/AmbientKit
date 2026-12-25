import Foundation
import Testing
@testable import AmbientKit

@MainActor
struct IdleMonitorTests {
    private let clock = ManualClock()

    @Test func becomesIdleAfterTheTimeout() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        await clock.advance(by: .seconds(59))
        #expect(!monitor.isIdle)
        await clock.advance(by: .seconds(1))
        #expect(monitor.isIdle)
    }

    @Test func activityStartsTheCountAgain() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        await clock.advance(by: .seconds(50))
        monitor.reportActivity()
        await clock.advance(by: .seconds(50))
        #expect(!monitor.isIdle)
        await clock.advance(by: .seconds(10))
        #expect(monitor.isIdle)
    }

    @Test func activityEndsTheIdleTime() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        await clock.advance(by: .seconds(60))
        #expect(monitor.isIdle)
        monitor.reportActivity()
        #expect(!monitor.isIdle)
        await clock.advance(by: .seconds(60))
        #expect(monitor.isIdle)
    }

    @Test func neverBecomesIdleWhilePaused() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        monitor.isPaused = true
        await clock.advance(by: .seconds(600))
        #expect(!monitor.isIdle)
        monitor.isPaused = false
        await clock.advance(by: .seconds(59))
        #expect(!monitor.isIdle)
        await clock.advance(by: .seconds(1))
        #expect(monitor.isIdle)
    }

    @Test func aNewTimeoutCountsFromNow() async {
        let monitor = IdleMonitor(timeout: .seconds(60), clock: clock)
        await clock.advance(by: .seconds(50))
        monitor.timeout = .seconds(20)
        await clock.advance(by: .seconds(19))
        #expect(!monitor.isIdle)
        await clock.advance(by: .seconds(1))
        #expect(monitor.isIdle)
    }
}
