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
    private let nextScene: () -> BreakScene
    private var scene: BreakScene?
    private let makePanels: (BreakPresentation) -> [any BreakPanel]
    private var panels: [any BreakPanel] = []
    private var presentedUntil: Pomodoro.Instant?

    init(nextScene: @escaping () -> BreakScene = { .next() },
         makePanels: @escaping (BreakPresentation) -> [any BreakPanel]) {
        self.nextScene = nextScene
        self.makePanels = makePanels
    }

    var isShowing: Bool { !panels.isEmpty }
    var hasFocus: Bool { panels.contains { $0.isKeyWindow } }

    func update(_ timer: Pomodoro, at now: Pomodoro.Instant, redisplay: Bool = false) {
        guard case let .rest(end) = timer.state, end > now else {
            scene = nil
            presentedUntil = nil
            dismiss()
            return
        }
        let time = now.duration(to: end).countdown
        if redisplay || presentedUntil != end {
            dismiss()
            let animate = presentedUntil != end
            if animate { scene = nextScene() }
            guard let scene else { return }
            panels = makePanels(BreakPresentation(scene: scene, time: time, animate: animate))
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
