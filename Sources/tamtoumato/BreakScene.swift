import AppKit

enum BreakScene: Int, CaseIterable {
    case meadow, station, orbit, lodge, eclipse, lanterns, reef, islands

    var title: String {
        switch self {
        case .meadow: "Cloudbreak"
        case .station: "Last Train"
        case .orbit: "Violet Orbit"
        case .lodge: "Moss Hollow"
        case .eclipse: "Event Horizon"
        case .lanterns: "Lantern Bay"
        case .reef: "Blue Hour"
        case .islands: "Sky Gardens"
        }
    }

    static func selection(in defaults: UserDefaults = .standard) -> Self? {
        (defaults.object(forKey: "breakScene") as? Int).flatMap(Self.init(rawValue:))
    }

    static func save(_ scene: Self?, in defaults: UserDefaults = .standard) {
        defaults.set(scene?.rawValue, forKey: "breakScene")
    }

    static func upcoming(in defaults: UserDefaults = .standard) -> Self {
        (defaults.object(forKey: "nextBreakScene") as? Int).flatMap(Self.init(rawValue:)) ?? .eclipse
    }

    static func next(in defaults: UserDefaults = .standard) -> Self {
        if let choice = selection(in: defaults) { return choice }
        let scene = upcoming(in: defaults)
        defaults.set((scene.rawValue + 1) % allCases.count, forKey: "nextBreakScene")
        return scene
    }
}

struct BreakPresentation {
    let scene: BreakScene
    let time: String
    let animate: Bool
}

struct BreakGeometry {
    let display: CGRect
    let primaryHeight: CGFloat

    func origin(_ anchor: CGPoint?) -> [String: Double] {
        guard let anchor, display.contains(anchor) else { return ["x": 360, "y": 6] }
        return ["x": (anchor.x - display.minX) * 480 / display.width,
                "y": (display.maxY - anchor.y) * 300 / display.height]
    }

    // Window Server measures from the top left of the primary display.
    func edge(_ bounds: CGRect) -> [String: Double]? {
        let frame = CGRect(x: display.minX, y: primaryHeight - display.maxY,
                           width: display.width, height: display.height)
        let clipped = bounds.intersection(frame)
        guard !clipped.isNull, clipped.minY >= frame.minY, clipped.width >= 140, clipped.height >= 78,
              clipped.width < frame.width * 0.97 || clipped.height < frame.height * 0.85 else { return nil }
        return ["x": (clipped.minX - frame.minX) * 480 / frame.width,
                "y": (clipped.minY - frame.minY) * 300 / frame.height,
                "w": clipped.width * 480 / frame.width]
    }

    func visibleEdges() -> [[String: Double]] {
        guard let rows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                     kCGNullWindowID) as? [[String: Any]] else { return [] }
        var edges: [[String: Double]] = []
        var covers: [CGRect] = []
        for row in rows {
            guard row[kCGWindowLayer as String] as? Int == 0,
                  row[kCGWindowOwnerPID as String] as? Int32 != ProcessInfo.processInfo.processIdentifier,
                  (row[kCGWindowAlpha as String] as? Double ?? 1) > 0.15,
                  let dictionary = row[kCGWindowBounds as String] as? NSDictionary,
                  let box = CGRect(dictionaryRepresentation: dictionary),
                  !covers.contains(where: { $0.contains(box) }) else { continue }
            covers.append(box)
            if let edge = edge(box) { edges.append(edge) }
            if edges.count == 8 { break }
        }
        return edges
    }
}
