import AppKit
import ApplicationServices
import CasementCore

/// Infrastructure: reads and moves the focused window through the
/// Accessibility API, and converts between AppKit and AX coordinates.
final class WindowMover {
    private struct Entry { let window: AXUIElement; let frame: CGRect }
    private var undoStack: [Entry] = []
    private var redoStack: [Entry] = []
    private let historyLimit = 30

    /// Returns false when nothing could be moved.
    @discardableResult
    func perform(_ action: Action) -> Bool {
        switch action {
        case .undo: return restore(from: &undoStack, into: &redoStack)
        case .redo: return restore(from: &redoStack, into: &undoStack)
        default: break
        }

        guard let window = focusedWindow(), let current = frame(of: window),
              let screen = screen(containing: current) else { return false }
        let usable = axRect(screen.visibleFrame)

        let target: CGRect?
        switch action {
        case .nextDisplay, .previousDisplay:
            // Left to right; stacked displays (same left edge) top to bottom.
            let screens = NSScreen.screens.sorted {
                $0.frame.minX != $1.frame.minX ? $0.frame.minX < $1.frame.minX : $0.frame.maxY > $1.frame.maxY
            }
            guard screens.count > 1, let i = screens.firstIndex(of: screen) else { return false }
            let step = action == .nextDisplay ? 1 : -1
            let next = screens[(i + step + screens.count) % screens.count]
            target = Layout.move(current, from: usable, to: axRect(next.visibleFrame))
        default:
            target = Layout.frame(for: action, current: current, in: usable)
        }

        guard let target, !target.isNull else { return false }
        push(Entry(window: window, frame: current), onto: &undoStack)
        redoStack.removeAll()
        setFrame(target.integral, of: window)
        return true
    }

    // MARK: History

    private func restore(from source: inout [Entry], into other: inout [Entry]) -> Bool {
        guard let entry = source.popLast() else { return false }
        if let now = frame(of: entry.window) { push(Entry(window: entry.window, frame: now), onto: &other) }
        setFrame(entry.frame, of: entry.window)
        return true
    }

    private func push(_ entry: Entry, onto stack: inout [Entry]) {
        stack.append(entry)
        if stack.count > historyLimit { stack.removeFirst() }
    }

    // MARK: Accessibility

    private func focusedWindow() -> AXUIElement? {
        guard let pid = AppTracker.shared.lastExternalPID else { return nil }
        let axApp = AXUIElementCreateApplication(pid)
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(axApp, kAXFocusedWindowAttribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return (value as! AXUIElement)
    }

    private func frame(of window: AXUIElement) -> CGRect? {
        var posRef: CFTypeRef?, sizeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &posRef) == .success,
              AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &sizeRef) == .success,
              let posRef, let sizeRef else { return nil }
        var origin = CGPoint.zero, size = CGSize.zero
        AXValueGetValue(posRef as! AXValue, .cgPoint, &origin)
        AXValueGetValue(sizeRef as! AXValue, .cgSize, &size)
        return CGRect(origin: origin, size: size)
    }

    private func setFrame(_ rect: CGRect, of window: AXUIElement) {
        var origin = rect.origin, size = rect.size
        guard let pos = AXValueCreate(.cgPoint, &origin), let sz = AXValueCreate(.cgSize, &size) else { return }

        // Apps with "enhanced UI" on animate every attribute change on its
        // own, which makes moves jumpy. Switch it off for the move.
        var pid: pid_t = 0
        AXUIElementGetPid(window, &pid)
        let app = AXUIElementCreateApplication(pid)
        let enhanced = "AXEnhancedUserInterface" as CFString
        var wasEnhanced: CFTypeRef?
        AXUIElementCopyAttributeValue(app, enhanced, &wasEnhanced)
        let restoreEnhanced = (wasEnhanced as? Bool) == true
        if restoreEnhanced { AXUIElementSetAttributeValue(app, enhanced, kCFBooleanFalse) }

        // Size, position, size: the first resize lets the window fit where it
        // is going, the second fixes apps that clamped it to the old screen.
        AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sz)
        AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, pos)
        AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sz)

        if restoreEnhanced { AXUIElementSetAttributeValue(app, enhanced, kCFBooleanTrue) }
    }

    // MARK: Screens and coordinates

    /// AppKit's origin is the bottom-left of the main display; AX's is its
    /// top-left. The conversion is its own inverse.
    private func axRect(_ r: CGRect) -> CGRect {
        let mainHeight = NSScreen.screens.first?.frame.height ?? 0
        return CGRect(x: r.minX, y: mainHeight - r.maxY, width: r.width, height: r.height)
    }

    private func screen(containing axFrame: CGRect) -> NSScreen? {
        let cocoa = axRect(axFrame)
        return NSScreen.screens.max { area($0.frame.intersection(cocoa)) < area($1.frame.intersection(cocoa)) }
            ?? NSScreen.main
    }

    private func area(_ r: CGRect) -> CGFloat { r.isNull ? 0 : r.width * r.height }
}

enum Permissions {
    static func isTrusted(prompt: Bool) -> Bool {
        AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": prompt] as CFDictionary)
    }
}
