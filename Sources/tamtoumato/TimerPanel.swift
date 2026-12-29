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
        VStack(spacing: 16) {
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
            .buttonStyle(.borderless)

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
        .frame(width: 296)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct ScheduleEditor: View {
    let onSave: (Schedule) -> Void
    let onClose: () -> Void
    @State private var focus: String
    @State private var shortBreak: String
    @State private var longBreak: String
    @State private var interval: String

    init(schedule: Schedule, onSave: @escaping (Schedule) -> Void, onClose: @escaping () -> Void) {
        self.onSave = onSave
        self.onClose = onClose
        _focus = State(initialValue: String(schedule.focus))
        _shortBreak = State(initialValue: String(schedule.shortBreak))
        _longBreak = State(initialValue: String(schedule.longBreak))
        _interval = State(initialValue: String(schedule.interval))
    }

    private var draft: Schedule {
        Schedule(focus: Int(focus) ?? 0, shortBreak: Int(shortBreak) ?? 0,
                 longBreak: Int(longBreak) ?? 0, interval: Int(interval) ?? 0)
    }

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 7, verticalSpacing: 10) {
            row("Focus", $focus)
            row("Short break", $shortBreak)
            row("Long break", $longBreak)
            row("Long break every", $interval, unit: interval == "1" ? "run" : "runs", range: Schedule.runs)
        }

        if !draft.isValid {
            Text("Use 1–999 minutes and 1–99 runs.")
                .font(.callout)
                .foregroundStyle(.red)
        }

        HStack(spacing: 8) {
            Spacer()
            Button("Cancel", action: onClose)
                .buttonStyle(.glass)
                .keyboardShortcut(.cancelAction)
            Button("Save") { onSave(draft) }
                .buttonStyle(.glassProminent)
                .keyboardShortcut(.defaultAction)
                .disabled(!draft.isValid)
        }
    }

    private func row(_ title: String, _ text: Binding<String>, unit: String = "min",
                     range: ClosedRange<Int> = Schedule.minutes) -> some View {
        let value = Int(text.wrappedValue) ?? 0
        let step = Binding(
            get: { min(range.upperBound, max(range.lowerBound, Int(text.wrappedValue) ?? 0)) },
            set: { text.wrappedValue = String($0) }
        )
        return GridRow {
            Text(title).frame(maxWidth: .infinity, alignment: .leading)
            TextField("", text: text)
                .accessibilityLabel(title)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
                .frame(width: 48)
                .foregroundStyle(range.contains(value) ? Color.primary : Color.red)
            Text(unit).foregroundStyle(.secondary)
            Stepper(title, value: step, in: range)
                .labelsHidden()
                .accessibilityValue("\(value) \(unit)")
        }
    }
}
