import SwiftUI

@main
@MainActor
final class App: NSObject, NSApplicationDelegate, @MainActor NSStatusItemExpandedInterfaceDelegate, NSPopoverDelegate {
    static func main() {
        let app = NSApplication.shared
        let delegate = App()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }

    private lazy var item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let panel = NSPopover()
    private var timer = Pomodoro(schedule: .load())
    private var confirmation = StartConfirmation()
    private var confirmationTimeout: Task<Void, Never>?
    private var tick: Timer?
    private var activity: NSObjectProtocol?
    private lazy var screens = BreakScreens { [weak self] time in
        if NSApp.isHidden { NSApp.unhideWithoutActivation() }
        var displays = NSScreen.screens
        if let main = NSScreen.main, let index = displays.firstIndex(of: main) {
            displays.swapAt(0, index)
        }
        return displays.map { screen in
            let window = BreakWindow(screen: screen, time: time) { [weak self] in self?.endBreak() }
            window.delegate = self
            return window
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        panel.behavior = .transient
        panel.delegate = self
        item.button?.addTrackingArea(NSTrackingArea(
            rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self, userInfo: nil
        ))
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(refresh(_:)), name: NSWorkspace.didWakeNotification, object: nil
        )
        configureItem()
    }

    private func configureItem() {
        guard let button = item.button else { return }
        closePanel()
        item.menu?.cancelTrackingWithoutAnimation()
        item.menu = nil
        item.expandedInterfaceDelegate = nil
        button.action = nil
        button.target = nil
        button.font = .monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .medium)
        button.imagePosition = .imageLeading
        button.image = nil
        button.title = ""
        button.toolTip = nil

        switch timer.state {
        case .idle:
            showTomato()
            button.target = self
            button.action = #selector(idleClick)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        case .focus, .paused:
            if case .paused = timer.state {
                button.image = NSImage(systemSymbolName: "pause.fill", accessibilityDescription: "Paused")
            }
            item.expandedInterfaceDelegate = self
        case .rest:
            let menu = NSMenu()
            menu.addItem(withTitle: "Show Break", action: #selector(showBreak), keyEquivalent: "").target = self
            menu.addItem(withTitle: "End Break", action: #selector(endBreak), keyEquivalent: "").target = self
            menu.addItem(.separator())
            menu.addItem(withTitle: "Quit tamtoumato", action: #selector(NSApplication.terminate(_:)),
                         keyEquivalent: "q").target = NSApp
            item.menu = menu
        }
    }

    private func showTomato() {
        guard let button = item.button else { return }
        button.image = TimerPanel.tomato
        button.title = ""
        button.toolTip = "Click twice to start \(timer.schedule.focus) minutes of focus. Right-click for settings."
        button.setAccessibilityLabel("tamtoumato, show start button")
    }

    @objc private func idleClick() {
        guard timer.state == .idle, let button = item.button else { return }
        let event = NSApp.currentEvent
        if panel.isShown {
            closePanel()
        } else if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            cancelStart()
            showPanel()
        } else if confirmation.confirm(at: .now) {
            confirmationTimeout?.cancel()
            confirmationTimeout = nil
            update(.start)
        } else if let deadline = confirmation.deadline {
            let minutes = timer.schedule.focus
            button.title = "Start \(minutes)m"
            button.image = NSImage(systemSymbolName: "play.fill", accessibilityDescription: nil)
            button.toolTip = "Click again to start. Move away to cancel."
            button.setAccessibilityLabel("Start \(minutes)-minute focus")
            confirmationTimeout?.cancel()
            confirmationTimeout = Task { [weak self] in
                try? await Task.sleep(until: deadline, clock: .continuous)
                guard !Task.isCancelled, self?.confirmation.deadline == deadline else { return }
                self?.cancelStart()
            }
        }
    }

    @objc private func mouseEntered(_ event: NSEvent) {}

    @objc private func mouseExited(_ event: NSEvent) {
        cancelStart()
    }

    private func cancelStart() {
        guard confirmation.deadline != nil else { return }
        confirmationTimeout?.cancel()
        confirmationTimeout = nil
        confirmation.cancel()
        showTomato()
    }

    func statusItem(_ statusItem: NSStatusItem, didBegin session: NSStatusItemExpandedInterfaceSession) {
        showPanel()
    }

    func statusItemDidEndExpandedInterfaceSession(_ statusItem: NSStatusItem, animated: Bool) {
        panel.performClose(nil)
    }

    private func showPanel() {
        guard let button = item.button else { return }
        let content = TimerPanel(
            timer: timer,
            onAction: { [weak self] in self?.update($0) },
            onSave: { [weak self] schedule in
                guard let self else { return }
                timer.configure(schedule)
                schedule.save()
                if timer.state == .idle { configureItem() } else { closePanel() }
            },
            onClose: { [weak self] in self?.closePanel() }
        )
        .onGeometryChange(for: CGSize.self) { $0.size } action: { [weak panel] size in
            guard let panel, panel.isShown, panel.contentSize != size else { return }
            panel.contentSize = size
        }
        let host = NSHostingController(rootView: content)
        host.sizingOptions = [.preferredContentSize, .intrinsicContentSize]
        host.view.setFrameSize(host.view.fittingSize)
        panel.contentViewController = host
        if NSApp.isHidden { NSApp.unhide(nil) }
        panel.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        host.view.window?.makeKey()
    }

    private func closePanel() {
        item.expandedInterfaceSession?.cancel()
        if panel.isShown { panel.close() }
    }

    func popoverDidClose(_ notification: Notification) {
        if !panel.isShown { item.expandedInterfaceSession?.cancel() }
    }

    @objc private func endBreak() { update(.endBreak) }
    @objc private func refresh(_ sender: Any) { update(.tick) }

    private func update(_ action: Pomodoro.Action) {
        let now = ContinuousClock.now
        let previous = timer.state
        timer.update(action, at: now)
        tick?.invalidate()
        tick = nil
        if previous != timer.state {
            configureItem()
            updateActivity()
        }

        screens.update(timer, at: now)
        if previous != timer.state {
            if case .rest = previous, NSApp.isActive { NSApp.hide(nil) }
            if case .rest = timer.state { requestBreakFocus() }
        }

        guard let remaining = timer.remaining(at: now) else { return }
        let time = remaining.countdown
        switch timer.state {
        case .idle: return
        case .paused:
            item.button?.title = time
            item.button?.setAccessibilityLabel("Paused, \(time) remaining")
            return
        case .focus:
            item.button?.title = time
            item.button?.setAccessibilityLabel("Focus, \(time) remaining")
        case .rest:
            item.button?.title = "Break \(time)"
            item.button?.setAccessibilityLabel("Break, \(time) remaining")
        }

        let fraction = Double(remaining.components.attoseconds) / 1e18
        let delay = fraction > 0 ? fraction : 1
        let next = Timer(timeInterval: delay, target: self, selector: #selector(refresh(_:)),
                         userInfo: nil, repeats: false)
        RunLoop.main.add(next, forMode: .common)
        tick = next
    }

    private func updateActivity() {
        switch timer.state {
        case .focus, .rest:
            guard activity == nil else { return }
            activity = ProcessInfo.processInfo.beginActivity(
                options: .userInitiatedAllowingIdleSystemSleep, reason: "Pomodoro countdown"
            )
        case .idle, .paused:
            if let activity { ProcessInfo.processInfo.endActivity(activity) }
            activity = nil
        }
    }

    @objc private func showBreak() {
        guard case .rest = timer.state else { return }
        screens.update(timer, at: .now, redisplay: true)
        requestBreakFocus()
    }

    private func requestBreakFocus() {
        if screens.isShowing && !screens.hasFocus && !NSApp.isActive { NSApp.activate() }
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        screens.focus()
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        if screens.isShowing { showBreak() }
    }

    func applicationWillTerminate(_ notification: Notification) {
        confirmationTimeout?.cancel()
        closePanel()
        tick?.invalidate()
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        screens.dismiss()
    }
}

extension App: NSWindowDelegate {
    func windowDidResignKey(_ notification: Notification) {
        guard let previous = notification.object as? BreakWindow else { return }
        // Allow another display's panel to take focus before treating this as an app switch.
        Task { @MainActor [weak self, weak previous] in
            guard let self, previous?.isVisible == true, !screens.hasFocus else { return }
            screens.dismiss()
        }
    }
}
