import ServiceManagement
import SwiftUI

struct TimerPanel: View {
    static let tomato: NSImage = {
        let image = NSImage(named: "Tomato") ?? NSImage(systemSymbolName: "timer", accessibilityDescription: nil)!
        image.isTemplate = true
        return image
    }()

    let timer: Pomodoro
    let onAction: (Pomodoro.Action) -> Void
    let onSave: (Schedule) -> Void
    let onClose: () -> Void
    @State private var editing = false

    private var showingSettings: Bool { editing || timer.state == .idle }

    private var paused: Bool {
        if case .paused = timer.state { return true }
        return false
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                Image(nsImage: Self.tomato)
                    .renderingMode(.template)
                    .foregroundStyle(.red)
                    .accessibilityHidden(true)
                Text(showingSettings ? "Timer Settings" : "Run \(timer.runNumber) of \(timer.schedule.interval)")
                Spacer()
                if !showingSettings {
                    Button("Timer Settings", systemImage: "slider.horizontal.3") { editing = true }
                        .help("Timer Settings")
                        .keyboardShortcut(",")
                }
                Button("Quit tamtoumato", systemImage: "power") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
                    .help("Quit tamtoumato")
            }
            .font(.headline)
            .labelStyle(.iconOnly)
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)

            if showingSettings {
                ScheduleEditor(schedule: timer.schedule, onSave: onSave, onClose: onClose)
            } else {
                HStack(spacing: 10) {
                    Button {
                        onAction(paused ? .resume : .pause)
                    } label: {
                        Label(paused ? "Resume" : "Pause", systemImage: paused ? "play.fill" : "pause.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.glassProminent)
                    .keyboardShortcut(.space, modifiers: [])
                    Button("End Session") { onAction(.endSession) }
                        .buttonStyle(.glass)
                }
                .controlSize(.large)
            }
        }
        .padding(16)
        .frame(width: showingSettings ? 336 : 296)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct ScheduleEditor: View {
    let onSave: (Schedule) -> Void
    let onClose: () -> Void
    @State private var draft: ScheduleDraft
    @State private var loginItem = LoginItem()

    init(schedule: Schedule, onSave: @escaping (Schedule) -> Void, onClose: @escaping () -> Void) {
        self.onSave = onSave
        self.onClose = onClose
        _draft = State(initialValue: ScheduleDraft(schedule))
    }

    var body: some View {
        GlassEffectContainer(spacing: 6) {
            VStack(spacing: 9) {
                ScheduleRow("Focus", text: $draft.focus)
                ScheduleRow("Short break", text: $draft.shortBreak)
                ScheduleRow("Long break", text: $draft.longBreak)
                ScheduleRow("Long break every", text: $draft.interval, range: Schedule.runs)
            }
        }

        if !draft.schedule.isValid {
            message("Use 1–999 minutes and 1–99 runs.")
        }

        Divider()

        HStack {
            Text("Start at Login")
            Spacer()
            Toggle("Start at Login", isOn: $loginItem.enabled)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }

        if loginItem.needsApproval {
            Button("Allow in Login Items…") { SMAppService.openSystemSettingsLoginItems() }
                .buttonStyle(.link)
        } else if let error = loginItem.error {
            message(error)
        }

        HStack(spacing: 8) {
            Button("Reset", systemImage: "arrow.counterclockwise") { draft.restoreDefaults() }
                .buttonStyle(.borderless)
                .help("Restore default times and run interval")
                .accessibilityLabel("Restore timer defaults")
                .disabled(draft.schedule == Schedule())
            Spacer()
            Button("Cancel", action: onClose)
                .buttonStyle(.glass)
                .keyboardShortcut(.cancelAction)
            Button("Save", action: save)
                .buttonStyle(.glassProminent)
                .keyboardShortcut(.defaultAction)
                .disabled(!draft.schedule.isValid)
        }
        .buttonBorderShape(.capsule)
        .controlSize(.large)
    }

    private func save() {
        let alreadyPending = loginItem.needsApproval
        guard draft.schedule.isValid, loginItem.save() else { return }
        let showApproval = loginItem.needsApproval && !alreadyPending
        onSave(draft.schedule)
        if showApproval { SMAppService.openSystemSettingsLoginItems() }
    }

    private func message(_ text: String) -> some View {
        Text(text)
            .font(.callout)
            .foregroundStyle(.red)
            .fixedSize(horizontal: false, vertical: true)
    }
}

private struct ScheduleRow: View {
    let title: String
    @Binding var text: String
    let range: ClosedRange<Int>
    @FocusState private var focused: Bool

    init(_ title: String, text: Binding<String>, range: ClosedRange<Int> = Schedule.minutes) {
        self.title = title
        _text = text
        self.range = range
    }

    private var value: Int { Int(text) ?? 0 }
    private var unit: String { range == Schedule.runs ? (value == 1 ? "run" : "runs") : "min" }

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            HStack(spacing: 0) {
                stepButton(-1)
                TextField("", text: $text)
                    .textFieldStyle(.plain)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .frame(width: 31)
                    .focused($focused)
                    .accessibilityLabel(title)
                    .accessibilityValue("\(text) \(unit)")
                Text(unit)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(width: 34, alignment: .leading)
                    .padding(.leading, 4)
                    .accessibilityHidden(true)
                stepButton(1)
            }
            .glassEffect(.regular, in: .capsule)
            .overlay {
                if focused || !range.contains(value) {
                    Capsule().strokeBorder(range.contains(value) ? Color.accentColor : .red, lineWidth: 1.5)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private func stepButton(_ delta: Int) -> some View {
        let increase = delta > 0
        return Button {
            let bounded = min(range.upperBound, max(range.lowerBound, value))
            text = String(range.contains(value) ? bounded + delta : bounded)
        } label: {
            Image(systemName: increase ? "plus" : "minus")
                .font(.system(size: 12, weight: .semibold))
                .frame(width: 32, height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel("\(increase ? "Increase" : "Decrease") \(title)")
        .disabled(increase ? value >= range.upperBound : value <= range.lowerBound)
    }
}
