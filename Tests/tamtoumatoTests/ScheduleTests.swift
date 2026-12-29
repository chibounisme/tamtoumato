import Foundation
import Testing
@testable import tamtoumato

struct ScheduleTests {
    let start = Pomodoro.Instant.now
    let custom = Schedule(focus: 45, shortBreak: 7, longBreak: 20, interval: 3)

    @Test func resetRestoresAllFieldsWithoutSavingOrRestartingFocus() {
        var timer = Pomodoro(schedule: custom)
        timer.update(.start, at: start)
        var draft = ScheduleDraft(timer.schedule)
        draft.focus = ""
        #expect(!draft.schedule.isValid)
        draft.restoreDefaults()
        #expect(draft.schedule == Schedule(focus: 25, shortBreak: 5, longBreak: 15, interval: 4))
        #expect(timer.schedule == custom)
        timer.configure(draft.schedule)
        #expect(timer.schedule == Schedule())
        #expect(timer.remaining(at: start)?.countdown == "45:00")
    }

    @Test func customCycleRepeats() {
        var timer = Pomodoro(schedule: custom)
        var now = start
        for run in [1, 2, 3, 1, 2, 3] {
            timer.update(.start, at: now)
            #expect(timer.runNumber == run)
            #expect(timer.remaining(at: now)?.countdown == "45:00")
            now += .seconds(45 * 60)
            timer.update(.tick, at: now)
            let duration = Duration.seconds((run == 3 ? 20 : 7) * 60)
            #expect(timer.state == .rest(until: now + duration))
            now += duration
            timer.update(.tick, at: now)
            #expect(timer.state == .idle)
        }
    }

    @Test func editsDoNotResetCountdown() {
        var timer = Pomodoro()
        timer.update(.start, at: start)
        timer.configure(custom)
        #expect(timer.state == .focus(until: start + .seconds(1500)))
        timer.update(.pause, at: start + .seconds(60))
        timer.configure(Schedule(focus: 120, shortBreak: 6, longBreak: 18, interval: 1))
        #expect(timer.state == .paused(.seconds(1440)))
        timer.update(.resume, at: start + .seconds(90))
        let end = start + .seconds(1530)
        timer.update(.tick, at: end)
        #expect(timer.state == .rest(until: end + .seconds(1080)))
        timer.update(.endBreak, at: end)
        timer.update(.start, at: end)
        #expect(timer.remaining(at: end)?.countdown == "120:00")
    }

    @Test func reducedIntervalCountsPriorRuns() {
        var timer = Pomodoro()
        var now = start
        for _ in 1...2 {
            timer.update(.start, at: now)
            now += .seconds(1500)
            timer.update(.tick, at: now)
            timer.update(.endBreak, at: now)
        }
        timer.configure(Schedule(interval: 2))
        timer.update(.start, at: now)
        #expect(timer.runNumber == 2)
        now += .seconds(1500)
        timer.update(.tick, at: now)
        #expect(timer.state == .rest(until: now + .seconds(900)))
        timer.update(.endBreak, at: now)
        #expect(timer.runNumber == 1)
    }

    @Test func savedScheduleSurvivesReload() throws {
        let suite = "tamtoumato-tests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(Schedule.load(from: defaults) == Schedule())
        custom.save(to: defaults)
        #expect(Schedule.load(from: defaults) == custom)
        Schedule(focus: 0).save(to: defaults)
        #expect(Schedule.load(from: defaults) == custom)
        defaults.set(["interval": 0], forKey: "schedule")
        #expect(Schedule.load(from: defaults) == Schedule())
    }

    @Test(arguments: [Schedule(focus: 0), Schedule(shortBreak: -5), Schedule(longBreak: 1000),
                      Schedule(interval: 0), Schedule(interval: 100)])
    func rejectsInvalidSchedule(_ schedule: Schedule) {
        var timer = Pomodoro(schedule: custom)
        timer.configure(schedule)
        #expect(timer.schedule == custom)
    }
}
