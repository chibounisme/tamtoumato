import Foundation

@MainActor
protocol BreakPanel: AnyObject {
    var time: String { get set }
    var isKeyWindow: Bool { get }
    func orderFrontRegardless()
    func makeKey()
    func orderOut(_ sender: Any?)
}

@MainActor
final class BreakScreens {
    private let makePanels: (String) -> [any BreakPanel]
    private var panels: [any BreakPanel] = []
    private var presentedUntil: Pomodoro.Instant?

    init(makePanels: @escaping (String) -> [any BreakPanel]) {
        self.makePanels = makePanels
    }

    var isShowing: Bool { !panels.isEmpty }
    var hasFocus: Bool { panels.contains { $0.isKeyWindow } }

    func update(_ timer: Pomodoro, at now: Pomodoro.Instant, redisplay: Bool = false) {
        guard case let .rest(end) = timer.state, end > now else {
            presentedUntil = nil
            dismiss()
            return
        }
        let time = now.duration(to: end).countdown
        if redisplay || presentedUntil != end {
            dismiss()
            panels = makePanels(time)
            guard !panels.isEmpty else { return }
            presentedUntil = end
            // Window ordering must not wait for app activation or keyboard focus.
            for panel in panels { panel.orderFrontRegardless() }
            focus()
        }
        for panel in panels { panel.time = time }
    }

    func focus() {
        if !hasFocus { panels.first?.makeKey() }
    }

    func dismiss() {
        let previous = panels
        panels = []
        for panel in previous { panel.orderOut(nil) }
    }
}
