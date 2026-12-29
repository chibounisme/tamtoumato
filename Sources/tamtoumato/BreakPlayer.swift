import SwiftUI
import WebKit

@MainActor
final class BreakPlayer: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
    let view: WKWebView
    private let scene: BreakScene
    private let animate: Bool
    private let origin: [String: Double]
    private let windows: [[String: Double]]
    private let onEnd: () -> Void
    private let onFailure: () -> Void
    private var timeout: Task<Void, Never>?
    private var ready = false
    private var stopped = false

    var time: String {
        didSet {
            if ready && time != oldValue { sendTime() }
        }
    }

    init(_ presentation: BreakPresentation, geometry: BreakGeometry? = nil, anchor: CGPoint? = nil,
         onEnd: @escaping () -> Void, onFailure: @escaping () -> Void) {
        scene = presentation.scene
        time = presentation.time
        animate = presentation.animate
        origin = geometry?.origin(anchor) ?? ["x": 360, "y": 6]
        windows = animate && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
            ? geometry?.visibleEdges() ?? [] : []
        self.onEnd = onEnd
        self.onFailure = onFailure
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        view = WKWebView(frame: .zero, configuration: config)
        super.init()
        view.navigationDelegate = self
        view.setValue(false, forKey: "drawsBackground")
        view.underPageBackgroundColor = .clear
        view.allowsMagnification = false
    }

    func load() {
        guard let url = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Breaks") else {
            fail()
            return
        }
        view.configuration.userContentController.add(self, name: "rest")
        view.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        timeout = Task { [weak self] in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled, let self, !ready else { return }
            fail()
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        let options: [String: Any] = [
            "scene": scene.rawValue, "time": time, "animate": animate,
            "reduced": NSWorkspace.shared.accessibilityDisplayShouldReduceMotion,
            "origin": origin, "windows": windows
        ]
        view.callAsyncJavaScript("await begin(options)", arguments: ["options": options], in: nil, in: .page) {
            [weak self] result in
            if case .failure = result { self?.fail() }
        }
    }

    private func sendTime() {
        view.callAsyncJavaScript("updateTime(value)", arguments: ["value": time], in: nil, in: .page) {
            [weak self] result in
            if case .failure = result { self?.fail() }
        }
    }

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard !stopped, message.webView === view, message.frameInfo.isMainFrame,
              let event = message.body as? String else { return }
        switch event {
        case "ready":
            ready = true
            timeout?.cancel()
            sendTime()
        case "failed": fail()
        case "done" where ready: onEnd()
        default: break
        }
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { fail() }

    private func fail() {
        guard !stopped else { return }
        stop()
        onFailure()
    }

    func stop() {
        stopped = true
        ready = false
        timeout?.cancel()
        view.configuration.userContentController.removeScriptMessageHandler(forName: "rest")
        view.navigationDelegate = nil
        view.stopLoading()
    }
}

struct BreakPreview: View {
    let scene: BreakScene
    let minutes: Int
    let onClose: () -> Void
    @State private var start = Date.now

    var body: some View {
        TimelineView(.periodic(from: start, by: 1)) { tick in
            let seconds = max(0, minutes * 60 - Int(tick.date.timeIntervalSince(start)))
            SceneView(scene: scene, time: Duration.seconds(seconds).countdown, onClose: onClose)
        }
    }

    private struct SceneView: NSViewRepresentable {
        let scene: BreakScene
        let time: String
        let onClose: () -> Void

        func makeCoordinator() -> BreakPlayer {
            let preview = BreakPresentation(scene: scene, time: time, animate: true)
            return BreakPlayer(preview, onEnd: onClose, onFailure: onClose)
        }

        func makeNSView(context: Context) -> WKWebView {
            context.coordinator.load()
            return context.coordinator.view
        }

        func updateNSView(_ view: WKWebView, context: Context) {
            context.coordinator.time = time
        }

        static func dismantleNSView(_ view: WKWebView, coordinator: BreakPlayer) {
            coordinator.stop()
        }
    }
}
