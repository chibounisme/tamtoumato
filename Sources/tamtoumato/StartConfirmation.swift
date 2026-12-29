import Foundation

struct StartConfirmation {
    private(set) var deadline: ContinuousClock.Instant?

    mutating func confirm(at now: ContinuousClock.Instant) -> Bool {
        if let deadline, now < deadline {
            cancel()
            return true
        }
        deadline = now + .seconds(5)
        return false
    }

    mutating func cancel() {
        deadline = nil
    }
}
