import Foundation

struct Schedule: Equatable {
    static let minutes = 1...999
    static let runs = 1...99

    var focus = 25
    var shortBreak = 5
    var longBreak = 15
    var interval = 4

    var isValid: Bool {
        Self.minutes.contains(focus) && Self.minutes.contains(shortBreak)
            && Self.minutes.contains(longBreak) && Self.runs.contains(interval)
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
