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
    let onShowBreak: () -> Void
    @State private var editing = false
    @State private var quit = QuitConfirmation()

    @ViewBuilder
    private var heading: some View {
        if editing {
            Text("Timer Settings")
        } else if case .rest = timer.state {
            Text("Break")
        } else {
            let state = isPaused ? "Paused" : "Focus"
            if quit.deadline != nil {
                Text(state)
            } else {
                HStack(spacing: 6) {
                    Text(state)
                    Image(systemName: "arrow.right")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text("\(timer.nextBreakMinutes) min break")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(state). Next break, \(timer.nextBreakMinutes) \(timer.nextBreakMinutes == 1 ? "minute" : "minutes").")
            }
        }
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                Image(nsImage: Self.tomato)
                    .renderingMode(.template)
                    .foregroundStyle(.red)
                    .accessibilityHidden(true)
                heading
                    .font(.headline)
                Spacer()
                if quit.deadline != nil {
                    Button("Confirm Quit", role: .destructive, action: requestQuit)
                        .buttonStyle(.glassProminent)
                        .tint(.red)
                        .buttonBorderShape(.capsule)
                    Button("Cancel Quit", systemImage: "xmark") { quit.cancel() }
                        .labelStyle(.iconOnly)
                        .help("Cancel Quit")
                } else {
                    if !editing {
                        Button("Timer Settings", systemImage: "slider.horizontal.3") { editing = true }
                            .labelStyle(.iconOnly)
                            .help("Timer Settings")
                            .keyboardShortcut(",")
                    }
                    Button("Quit tamtoumato", systemImage: "power", action: requestQuit)
                        .labelStyle(.iconOnly)
                        .help("Quit tamtoumato")
                        .keyboardShortcut("q")
                }
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)

            if editing {
                ScheduleEditor(schedule: timer.schedule, onSave: onSave, onClose: onClose)
            } else {
                HStack(spacing: 10) {
                    switch timer.state {
                    case .idle:
                        primary("Start \(timer.schedule.focus)m", icon: "play.fill") { onAction(.start) }
                    case .focus, .paused:
                        let paused = isPaused
                        primary(paused ? "Resume" : "Pause", icon: paused ? "play.fill" : "pause.fill") {
                            onAction(paused ? .resume : .pause)
                        }
                        Button("End Session") { onAction(.endSession) }
                            .buttonStyle(.glass)
                    case .rest:
                        primary("Show Break", icon: "cup.and.saucer.fill", action: onShowBreak)
                        Button("End Break") { onAction(.endBreak) }
                            .buttonStyle(.glass)
                    }
                }
                .controlSize(.large)
            }
        }
        .padding(16)
        .frame(width: editing ? 336 : 296)
        .fixedSize(horizontal: false, vertical: true)
        .task(id: quit.deadline) {
            guard let deadline = quit.deadline else { return }
            try? await Task.sleep(until: deadline, clock: .continuous)
            if !Task.isCancelled, quit.deadline == deadline { quit.cancel() }
        }
    }

    private var isPaused: Bool {
        if case .paused = timer.state { return true }
        return false
    }

    private func primary(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon).frame(maxWidth: .infinity)
        }
        .buttonStyle(.glassProminent)
        .keyboardShortcut(.space, modifiers: [])
    }

    private func requestQuit() {
        if quit.confirm(at: .now) { NSApp.terminate(nil) }
    }
}

private struct ScheduleEditor: View {
    let onSave: (Schedule) -> Void
    let onClose: () -> Void
    @State private var draft: ScheduleDraft
    @State private var loginItem = LoginItem()
    @State private var selectedScene = BreakScene.selection()
    @State private var previewing = false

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
                ScheduleRow("Long break every", text: $draft.interval, range: Schedule.sessions)
                    .help("Only completed focus sessions count toward a long break.")
            }
        }

        if !draft.schedule.isValid {
            message("Use 1–999 minutes and 1–99 sessions.")
        }

        Divider()

        GlassEffectContainer(spacing: 6) {
            HStack(spacing: 8) {
                Text("Break Scene")
                Spacer()
                Menu {
                    Picker("Break Scene", selection: $selectedScene) {
                        Text("Rotate Automatically").tag(BreakScene?.none)
                        Divider()
                        ForEach(BreakScene.allCases, id: \.self) { scene in
                            Text(scene.title).tag(Optional(scene))
                        }
                    }
                    .pickerStyle(.inline)
                } label: {
                    Text(selectedScene?.title ?? "Automatic")
                        .lineLimit(1)
                        .frame(minWidth: 92)
                }
                .menuStyle(.button)
                .buttonStyle(.glass)
                .buttonBorderShape(.capsule)
                .accessibilityLabel("Break Scene")
                .accessibilityValue(selectedScene?.title ?? "Rotate Automatically")
                .help("Choose a scene or rotate through all eight")
                Button(previewing ? "Close Preview" : "Preview Scene",
                       systemImage: previewing ? "xmark" : "play.fill") {
                    previewing.toggle()
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .help(previewing ? "Close preview" : "Preview the selected scene")
            }
            .controlSize(.regular)
        }

        if previewing {
            let scene = selectedScene ?? BreakScene.upcoming()
            let minutes = draft.schedule.shortBreak
            BreakPreview(scene: scene, minutes: Schedule.minutes.contains(minutes) ? minutes : Schedule().shortBreak) {
                previewing = false
            }
                .id(scene)
                .frame(height: 190)
                .background(.black)
                .clipShape(.rect(cornerRadius: 16))
        }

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
                .help("Restore default times and long break frequency")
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
        BreakScene.save(selectedScene)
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
    private var unit: String { range == Schedule.sessions ? (value == 1 ? "session" : "sessions") : "min" }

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
                    .frame(width: 54, alignment: .leading)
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
