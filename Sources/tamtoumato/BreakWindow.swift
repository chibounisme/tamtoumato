import SwiftUI

final class BreakWindow: NSPanel, BreakPanel {
    private let view: NSHostingView<BreakView>
    private var escape: Task<Void, Never>?

    var time: String {
        get { view.rootView.time }
        set { view.rootView.time = newValue }
    }

    init(screen: NSScreen, time: String, onEnd: @escaping () -> Void) {
        view = NSHostingView(rootView: BreakView(time: time, onEnd: onEnd))
        super.init(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
        isReleasedWhenClosed = false
        isOpaque = true
        hasShadow = false
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = false
        isMovable = false
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .canJoinAllApplications, .fullScreenAuxiliary, .ignoresCycle]
        backgroundColor = NSColor(BreakView.background)
        view.sizingOptions = []
        contentView = view
        setFrame(screen.frame, display: false)
    }

    override var canBecomeKey: Bool { true }

    override func sendEvent(_ event: NSEvent) {
        if event.type == .leftMouseDown, !isKeyWindow { makeKey() }
        guard event.type == .keyDown || event.type == .keyUp else {
            super.sendEvent(event)
            return
        }
        if event.type == .keyDown, event.modifierFlags.contains(.command),
           event.charactersIgnoringModifiers == "q" {
            NSApp.terminate(nil)
            return
        }
        guard event.keyCode == 53, !event.isARepeat else { return }
        cancelHold()
        if event.type == .keyDown {
            escape = Task { [weak self] in
                try? await Task.sleep(for: .seconds(BreakView.holdTime))
                guard !Task.isCancelled, let self, isKeyWindow else { return }
                view.rootView.onEnd()
            }
        }
    }

    override func resignKey() {
        cancelHold()
        super.resignKey()
    }

    private func cancelHold() {
        escape?.cancel()
        escape = nil
    }
}

struct BreakView: View {
    static let holdTime = 1.5
    static let background = Color(red: 33/255, green: 29/255, blue: 36/255)
    private let coral = Color(red: 1, green: 112/255, blue: 91/255)
    private let ivory = Color(red: 1, green: 246/255, blue: 237/255)
    var time: String
    let onEnd: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width * 0.145, geometry.size.height * 0.23, 220)
            VStack(spacing: 0) {
                Text("Break")
                    .font(.system(size: max(20, size * 0.27), weight: .medium))
                Text("\(time.dropLast(3))\(Text(":").foregroundStyle(coral))\(time.suffix(2))")
                    .font(.system(size: size, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .accessibilityLabel("Break, \(time) remaining")
            }
            .foregroundStyle(ivory)
            .offset(y: -size * 0.19)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                Text("Hold Esc to end break")
                    .font(.system(size: max(14, size * 0.125)))
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .contentShape(Rectangle())
                    .glassEffect(.regular, in: .capsule)
                    .environment(\.colorScheme, .dark)
                    .onLongPressGesture(minimumDuration: Self.holdTime, perform: onEnd)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { onEnd() }
                    .padding(.bottom, geometry.size.height * 0.06)
            }
        }
        .background(Self.background.ignoresSafeArea())
    }
}
