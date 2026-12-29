import SwiftUI

final class BreakWindow: NSPanel, BreakPanel {
    private let onEnd: () -> Void
    private var player: BreakPlayer?
    private var fallback: NSHostingView<BreakFallback>?

    var time: String {
        didSet {
            guard oldValue != time else { return }
            fallback?.rootView.time = time
            player?.time = time
        }
    }

    init(screen: NSScreen, presentation: BreakPresentation, anchor: CGPoint?, onEnd: @escaping () -> Void) {
        self.onEnd = onEnd
        time = presentation.time
        super.init(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        isReleasedWhenClosed = false
        isOpaque = false
        hasShadow = false
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = false
        isMovable = false
        level = NSWindow.Level(rawValue: NSWindow.Level.statusBar.rawValue + 1)
        collectionBehavior = [.canJoinAllSpaces, .canJoinAllApplications, .fullScreenAuxiliary, .ignoresCycle]
        backgroundColor = .clear
        setFrame(screen.frame, display: false)
        let geometry = BreakGeometry(display: screen.frame,
                                     primaryHeight: NSScreen.screens.first?.frame.height ?? screen.frame.height)
        let player = BreakPlayer(presentation, geometry: geometry, anchor: anchor, onEnd: onEnd) { [weak self] in
            self?.showFallback()
        }
        self.player = player
        player.view.frame = CGRect(origin: .zero, size: screen.frame.size)
        contentView = player.view
        player.load()
    }

    private func showFallback() {
        player = nil
        let view = NSHostingView(rootView: BreakFallback(time: time, onEnd: onEnd))
        view.sizingOptions = []
        fallback = view
        contentView = view
    }

    override func orderOut(_ sender: Any?) {
        player?.stop()
        player = nil
        super.orderOut(sender)
    }

    override var canBecomeKey: Bool { true }

    override func sendEvent(_ event: NSEvent) {
        if event.type == .leftMouseDown, !isKeyWindow { makeKey() }
        if event.type == .keyDown {
            if event.modifierFlags.contains(.command), event.charactersIgnoringModifiers == "q" {
                NSApp.terminate(nil)
            } else if !event.isARepeat, [36, 53, 76].contains(event.keyCode) {
                onEnd()
            }
            return
        }
        super.sendEvent(event)
    }
}

private struct BreakFallback: View {
    var time: String
    let onEnd: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            Text("Break").font(.title)
            Text(time).font(.system(size: 100, weight: .bold, design: .rounded)).monospacedDigit()
            Button("End Break", action: onEnd).buttonStyle(.glass)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.08, green: 0.09, blue: 0.15))
    }
}
