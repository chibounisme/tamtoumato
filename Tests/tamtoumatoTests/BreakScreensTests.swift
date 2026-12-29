import Testing
@testable import tamtoumato

@MainActor
private final class TestPanel: BreakPanel {
    var time = ""
    var isKeyWindow = false
    var visible = false
    var focusRequests = 0
    func orderFrontRegardless() { visible = true }
    func makeKey() { focusRequests += 1 }
    func orderOut(_ sender: Any?) { visible = false }
}

@MainActor
struct BreakScreensTests {
    @Test func expiryShowsEveryPanelBeforeKeyboardFocusArrives() {
        let first = TestPanel()
        let second = TestPanel()
        var creations = 0
        let screens = BreakScreens(nextScene: { .meadow }) { _ in
            creations += 1
            return [first, second]
        }
        let start = Pomodoro.Instant.now
        let end = start + .seconds(60)
        var timer = Pomodoro(schedule: Schedule(focus: 1))
        timer.update(.start, at: start)
        screens.update(timer, at: start)
        #expect(creations == 0)

        timer.update(.tick, at: end)
        screens.update(timer, at: end)
        #expect(first.visible && second.visible)
        #expect(first.focusRequests == 1)
        #expect(first.time == "05:00" && second.time == "05:00")

        first.isKeyWindow = true
        screens.update(timer, at: end + .seconds(1))
        #expect(creations == 1)
        #expect(first.time == "04:59" && second.time == "04:59")
        timer.update(.tick, at: end + .seconds(300))
        screens.update(timer, at: end + .seconds(300))
        #expect(!first.visible && !second.visible)
    }

    @Test func endBreakClosesPanelsEvenIfFocusNeverArrived() {
        let panel = TestPanel()
        let screens = BreakScreens(nextScene: { .meadow }) { _ in [panel] }
        let now = Pomodoro.Instant.now
        var timer = Pomodoro(schedule: Schedule(focus: 1, interval: 1))
        timer.update(.start, at: now - .seconds(60))
        timer.update(.tick, at: now)
        screens.update(timer, at: now)
        #expect(panel.visible && panel.time == "15:00")
        timer.update(.endBreak, at: now)
        screens.update(timer, at: now)
        #expect(!panel.visible)
    }

    @Test func restoreAndReconnectKeepTheOriginalDeadline() {
        var display = TestPanel()
        var appearances: [BreakPresentation] = []
        var calls = 0
        let screens = BreakScreens(nextScene: {
            calls += 1
            return .orbit
        }) { presentation in
            appearances.append(presentation)
            return [display]
        }
        let now = Pomodoro.Instant.now
        var timer = Pomodoro(schedule: Schedule(focus: 1))
        timer.update(.start, at: now - .seconds(60))
        timer.update(.tick, at: now)
        screens.update(timer, at: now)
        let detached = display
        display = TestPanel()
        screens.update(timer, at: now + .seconds(10), redisplay: true)
        #expect(!detached.visible && display.visible)
        #expect(display.time == "04:50")
        screens.dismiss()
        screens.update(timer, at: now + .seconds(20))
        #expect(!display.visible)
        screens.update(timer, at: now + .seconds(30), redisplay: true)
        #expect(display.visible && display.time == "04:30")
        #expect(calls == 1)
        #expect(appearances.map(\.animate) == [true, false, false])
        #expect(appearances.allSatisfy { $0.scene == .orbit })
    }
}
