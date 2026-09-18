import CoreGraphics

/// Every window action Casement knows. Raw values are stable ids.
public enum Action: String, CaseIterable, Sendable {
    case leftHalf, rightHalf, topHalf, bottomHalf
    case upperLeft, upperRight, lowerLeft, lowerRight
    case center, fullscreen
    case nextThird, previousThird
    case nextDisplay, previousDisplay
    case larger, smaller
    case undo, redo

    public var title: String {
        switch self {
        case .leftHalf: "Left Half"
        case .rightHalf: "Right Half"
        case .topHalf: "Top Half"
        case .bottomHalf: "Bottom Half"
        case .upperLeft: "Upper Left"
        case .upperRight: "Upper Right"
        case .lowerLeft: "Lower Left"
        case .lowerRight: "Lower Right"
        case .center: "Center"
        case .fullscreen: "Fullscreen"
        case .nextThird: "Next Third"
        case .previousThird: "Previous Third"
        case .nextDisplay: "Next Display"
        case .previousDisplay: "Previous Display"
        case .larger: "Make Larger"
        case .smaller: "Make Smaller"
        case .undo: "Undo Last Move"
        case .redo: "Redo Last Move"
        }
    }
}

/// Pure geometry. All rects use top-left-origin screen coordinates
/// (the space the Accessibility API uses), so "top" means small y.
public enum Layout {
    /// How close a window must be to a slot to count as "already there".
    /// Generous because some apps (terminals) snap their size to a grid.
    public static let tolerance: CGFloat = 20
    public static let resizeStep: CGFloat = 30
    public static let minimumSize = CGSize(width: 240, height: 160)

    /// Target frame for a single-screen action, given the window's current
    /// frame and the usable area of its screen. Repeating a half action
    /// cycles 1/2 → 2/3 → 1/3, like Spectacle did.
    public static func frame(for action: Action, current: CGRect, in s: CGRect) -> CGRect? {
        let fractions: [CGFloat] = [1.0 / 2, 2.0 / 3, 1.0 / 3]
        switch action {
        case .leftHalf:
            return cycle(current, fractions.map { CGRect(x: s.minX, y: s.minY, width: s.width * $0, height: s.height) })
        case .rightHalf:
            return cycle(current, fractions.map { CGRect(x: s.maxX - s.width * $0, y: s.minY, width: s.width * $0, height: s.height) })
        case .topHalf:
            return cycle(current, fractions.map { CGRect(x: s.minX, y: s.minY, width: s.width, height: s.height * $0) })
        case .bottomHalf:
            return cycle(current, fractions.map { CGRect(x: s.minX, y: s.maxY - s.height * $0, width: s.width, height: s.height * $0) })
        case .upperLeft:
            return CGRect(x: s.minX, y: s.minY, width: s.width / 2, height: s.height / 2)
        case .upperRight:
            return CGRect(x: s.midX, y: s.minY, width: s.width / 2, height: s.height / 2)
        case .lowerLeft:
            return CGRect(x: s.minX, y: s.midY, width: s.width / 2, height: s.height / 2)
        case .lowerRight:
            return CGRect(x: s.midX, y: s.midY, width: s.width / 2, height: s.height / 2)
        case .fullscreen:
            return s
        case .center:
            let w = min(current.width, s.width), h = min(current.height, s.height)
            return CGRect(x: s.midX - w / 2, y: s.midY - h / 2, width: w, height: h)
        case .nextThird, .previousThird:
            let slots = thirds(of: s)
            let step = action == .nextThird ? 1 : -1
            guard let i = slots.firstIndex(where: { approxEqual($0, current) }) else { return slots[0] }
            return slots[(i + step + slots.count) % slots.count]
        case .larger:
            return current.insetBy(dx: -resizeStep, dy: -resizeStep).intersection(s)
        case .smaller:
            let r = current.insetBy(dx: resizeStep, dy: resizeStep)
            guard r.width >= minimumSize.width, r.height >= minimumSize.height else { return current }
            return r
        case .nextDisplay, .previousDisplay, .undo, .redo:
            return nil // need more than one screen or history: handled by the caller
        }
    }

    /// Moves a window to another screen, keeping its relative position and size.
    public static func move(_ window: CGRect, from source: CGRect, to target: CGRect) -> CGRect {
        let sx = target.width / source.width, sy = target.height / source.height
        let r = CGRect(
            x: target.minX + (window.minX - source.minX) * sx,
            y: target.minY + (window.minY - source.minY) * sy,
            width: window.width * sx,
            height: window.height * sy
        ).intersection(target)
        return r.isNull ? target : r
    }

    /// Thirds run left-to-right on landscape screens, top-to-bottom on portrait.
    public static func thirds(of s: CGRect) -> [CGRect] {
        if s.width >= s.height {
            let w = s.width / 3
            return (0..<3).map { CGRect(x: s.minX + CGFloat($0) * w, y: s.minY, width: w, height: s.height) }
        }
        let h = s.height / 3
        return (0..<3).map { CGRect(x: s.minX, y: s.minY + CGFloat($0) * h, width: s.width, height: h) }
    }

    public static func approxEqual(_ a: CGRect, _ b: CGRect) -> Bool {
        abs(a.minX - b.minX) <= tolerance && abs(a.minY - b.minY) <= tolerance
            && abs(a.width - b.width) <= tolerance && abs(a.height - b.height) <= tolerance
    }

    private static func cycle(_ current: CGRect, _ slots: [CGRect]) -> CGRect {
        guard let i = slots.firstIndex(where: { approxEqual($0, current) }) else { return slots[0] }
        return slots[(i + 1) % slots.count]
    }
}
