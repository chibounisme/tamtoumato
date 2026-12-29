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
    private var tick: Timer?
    private var activity: NSObjectProtocol?
    private lazy var screens = BreakScreens { [weak self] presentation in
        if NSApp.isHidden { NSApp.unhideWithoutActivation() }
        let anchor = self?.statusIconCenter
        var displays = NSScreen.screens
        if let main = NSScreen.main, let index = displays.firstIndex(of: main) {
            displays.swapAt(0, index)
        }
        return displays.map { screen in
            let window = BreakWindow(screen: screen, presentation: presentation, anchor: anchor) { [weak self] in self?.endBreak() }
            window.delegate = self
            return window
        }
    }

    private var statusIconCenter: CGPoint? {
        guard let button = item.button, let bar = button.window else { return nil }
        let bounds = bar.convertToScreen(button.convert(button.bounds, to: nil))
        return CGPoint(x: bounds.minX + 12, y: bounds.midY)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        panel.behavior = .transient
        panel.delegate = self
        item.autosaveName = "tamtoumato"
        item.expandedInterfaceDelegate = self
        if let button = item.button {
            let font = NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .semibold)
            if let rounded = font.fontDescriptor.withDesign(.rounded) {
                button.font = NSFont(descriptor: rounded, size: font.pointSize) ?? font
            } else {
                button.font = font
            }
            button.imagePosition = .imageLeading
            button.target = self
            button.action = #selector(handleStatusClick)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(refresh(_:)), name: NSWorkspace.didWakeNotification, object: nil
        )
        configureItem()
    }

    private func configureItem() {
        guard let button = item.button else { return }
        closePanel()
        button.toolTip = nil
        switch timer.state {
        case .idle:
            button.image = TimerPanel.tomato
            button.title = ""
            button.toolTip = "tamtoumato"
            button.setAccessibilityLabel("tamtoumato, open timer menu")
        case .focus:
            button.image = TimerPanel.tomato
        case .paused:
            button.image = NSImage(systemSymbolName: "pause.fill", accessibilityDescription: "Paused")
        case .rest:
            button.image = NSImage(systemSymbolName: "cup.and.saucer.fill", accessibilityDescription: "Break")
        }
    }

    @objc private func handleStatusClick() {
        // AppKit handles tracked clicks through the expanded interface delegate.
        guard item.expandedInterfaceSession == nil else { return }
        if panel.isShown { closePanel() } else { showPanel() }
    }

    func statusItem(_ statusItem: NSStatusItem, didBegin session: NSStatusItemExpandedInterfaceSession) {
        showPanel()
    }

    func statusItemDidEndExpandedInterfaceSession(_ statusItem: NSStatusItem, animated: Bool) {
        panel.performClose(nil)
    }

    private func showPanel() {
        guard !panel.isShown, let button = item.button else { return }
        let content = TimerPanel(
            timer: timer,
            onAction: { [weak self] in self?.update($0) },
            onSave: { [weak self] schedule in
                guard let self else { return }
                timer.configure(schedule)
                schedule.save()
                closePanel()
            },
            onClose: { [weak self] in self?.closePanel() },
            onShowBreak: { [weak self] in
                self?.closePanel()
                self?.showBreak()
            }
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
        guard !panel.isShown else { return }
        panel.contentViewController = nil
        item.expandedInterfaceSession?.cancel()
    }

    private func endBreak() { update(.endBreak) }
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
        item.button?.title = time
        switch timer.state {
        case .idle: return
        case .paused:
            item.button?.setAccessibilityLabel("Paused, \(time) remaining")
            return
        case .focus:
            item.button?.setAccessibilityLabel("Focus, \(time) remaining")
        case .rest:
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

    private func showBreak() {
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
