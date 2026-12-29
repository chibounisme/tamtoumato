import Foundation

struct Pomodoro {
    typealias Instant = ContinuousClock.Instant

    enum State: Equatable {
        case idle
        case focus(until: Instant)
        case paused(Duration)
        case rest(until: Instant)
    }

    enum Action {
        case start, pause, resume, endSession, endBreak, tick
    }

    private(set) var state = State.idle
    private(set) var schedule: Schedule
    private var completedSinceLongBreak = 0

    init(schedule: Schedule = Schedule()) {
        self.schedule = schedule.isValid ? schedule : Schedule()
    }

    private var longBreakDue: Bool { completedSinceLongBreak + 1 >= schedule.interval }
    var nextBreakMinutes: Int { longBreakDue ? schedule.longBreak : schedule.shortBreak }

    mutating func configure(_ schedule: Schedule) {
        guard schedule.isValid else { return }
        self.schedule = schedule
    }

    mutating func update(_ action: Action, at now: Instant) {
        if case let .focus(end) = state, now >= end {
            state = .rest(until: end + .seconds(nextBreakMinutes * 60))
            completedSinceLongBreak = longBreakDue ? 0 : completedSinceLongBreak + 1
        }
        if case let .rest(end) = state, now >= end {
            state = .idle
        }

        switch (state, action) {
        case (.idle, .start):
            state = .focus(until: now + .seconds(schedule.focus * 60))
        case let (.focus(end), .pause):
            state = .paused(now.duration(to: end))
        case let (.paused(time), .resume):
            state = .focus(until: now + time)
        case (.focus, .endSession), (.paused, .endSession), (.rest, .endBreak):
            state = .idle
        default:
            break
        }
    }

    func remaining(at now: Instant) -> Duration? {
        switch state {
        case .idle: nil
        case .focus(let end), .rest(let end): max(.zero, now.duration(to: end))
        case .paused(let time): time
        }
    }
}

extension Duration {
    var countdown: String {
        let (seconds, fraction) = components
        let total = Int(seconds) + (fraction > 0 ? 1 : 0)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
