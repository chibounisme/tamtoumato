import Testing
@testable import tamtoumato

struct PomodoroTests {
    let start = Pomodoro.Instant.now

    @Test func countdownStartsOnConfirmation() {
        var timer = Pomodoro()
        var prompt = StartConfirmation()
        let firstClick = prompt.confirm(at: start - .seconds(3))
        #expect(!firstClick)
        #expect(timer.remaining(at: start) == nil)
        if prompt.confirm(at: start) { timer.update(.start, at: start) }
        #expect(prompt.deadline == nil)
        #expect(timer.remaining(at: start)?.countdown == "25:00")
        #expect(timer.remaining(at: start + .seconds(1))?.countdown == "24:59")
        #expect(timer.remaining(at: start + .milliseconds(1_499_999))?.countdown == "00:01")
    }

    @Test func cancelledPromptNeedsTwoFreshClicks() {
        var prompt = StartConfirmation()
        let firstClick = prompt.confirm(at: start)
        #expect(!firstClick)
        prompt.cancel()
        let clicks = [1, 2, 3].map { prompt.confirm(at: start + .seconds($0)) }
        #expect(clicks == [false, true, false])
    }

    @Test func expiredPromptCannotStartFocus() {
        var prompt = StartConfirmation()
        let clicks = [0, 5, 60, 61].map { prompt.confirm(at: start + .seconds($0)) }
        #expect(clicks == [false, false, false, true])
    }

    @Test func pauseKeepsFractionalSeconds() {
        var timer = Pomodoro()
        timer.update(.start, at: start)
        timer.update(.pause, at: start + .milliseconds(61_300))
        let later = start + .seconds(10_000)
        timer.update(.tick, at: later)
        #expect(timer.remaining(at: later)?.countdown == "23:59")
        timer.update(.resume, at: later)
        #expect(timer.state == .focus(until: later + .milliseconds(1_438_700)))
    }

    @Test func breaksStartAutomaticallyAndFocusWaits() {
        var timer = Pomodoro()
        var now = start
        for session in 1...8 {
            timer.update(.start, at: now)
            now += .seconds(1500)
            timer.update(.tick, at: now)
            let long = session.isMultiple(of: 4)
            #expect(timer.remaining(at: now)?.countdown == (long ? "15:00" : "05:00"))
            now += .seconds(long ? 900 : 300)
            timer.update(.tick, at: now)
            #expect(timer.state == .idle)
        }
    }

    @Test func onlyCompletedSessionsCount() {
        var timer = Pomodoro()
        var now = start
        for i in 0..<2 {
            timer.update(.start, at: now)
            now += .seconds(120)
            if i == 1 { timer.update(.pause, at: now) }
            timer.update(.endSession, at: now)
            #expect(timer.state == .idle)
        }
        for i in 1...4 {
            timer.update(.start, at: now)
            now += .seconds(1500)
            timer.update(.tick, at: now)
            #expect(timer.state == .rest(until: now + .seconds(i == 4 ? 900 : 300)))
            timer.update(.endBreak, at: now)
            #expect(timer.state == .idle)
        }
    }

    @Test(arguments: [Pomodoro.Action.pause, .endSession, .start])
    func oldMenuActionCannotCancelBreak(_ action: Pomodoro.Action) {
        var timer = Pomodoro()
        timer.update(.start, at: start)
        timer.update(action, at: start + .seconds(1500))
        #expect(timer.state == .rest(until: start + .seconds(1800)))
    }

    @Test func wakeDuringBreak() {
        var timer = Pomodoro()
        timer.update(.start, at: start)
        let wake = start + .seconds(1561)
        timer.update(.tick, at: wake)
        #expect(timer.remaining(at: wake)?.countdown == "03:59")
    }

    @Test func sleepThroughWholeBreak() {
        var timer = Pomodoro()
        timer.update(.start, at: start)
        timer.update(.tick, at: start + .seconds(3600))
        #expect(timer.state == .idle)
    }
}
