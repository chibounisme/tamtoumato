import Foundation

struct Schedule: Equatable {
    static let minutes = 1...999
    static let sessions = 1...99

    var focus = 25
    var shortBreak = 5
    var longBreak = 15
    var interval = 4

    var isValid: Bool {
        Self.minutes.contains(focus) && Self.minutes.contains(shortBreak)
            && Self.minutes.contains(longBreak) && Self.sessions.contains(interval)
    }

    static func load(from defaults: UserDefaults = .standard) -> Self {
        guard let values = defaults.dictionary(forKey: "schedule") as? [String: Int],
              let focus = values["focus"], let short = values["shortBreak"],
              let long = values["longBreak"], let interval = values["interval"] else { return Self() }
        let schedule = Self(focus: focus, shortBreak: short, longBreak: long, interval: interval)
        return schedule.isValid ? schedule : Self()
    }

    func save(to defaults: UserDefaults = .standard) {
        guard isValid else { return }
        defaults.set(["focus": focus, "shortBreak": shortBreak, "longBreak": longBreak,
                      "interval": interval], forKey: "schedule")
    }
}

struct ScheduleDraft {
    var focus: String
    var shortBreak: String
    var longBreak: String
    var interval: String

    init(_ schedule: Schedule) {
        focus = String(schedule.focus)
        shortBreak = String(schedule.shortBreak)
        longBreak = String(schedule.longBreak)
        interval = String(schedule.interval)
    }

    var schedule: Schedule {
        Schedule(focus: Int(focus) ?? 0, shortBreak: Int(shortBreak) ?? 0,
                 longBreak: Int(longBreak) ?? 0, interval: Int(interval) ?? 0)
    }

    mutating func restoreDefaults() {
        self = ScheduleDraft(Schedule())
    }
}
