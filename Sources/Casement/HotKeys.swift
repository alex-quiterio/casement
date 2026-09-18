import AppKit
import Carbon.HIToolbox
import CasementCore

/// A key combo in Carbon terms. RegisterEventHotKey still works on current
/// macOS and, unlike an event tap, needs no Input Monitoring permission.
/// (macOS 15+ blocks combos whose only modifiers are ⌥ or ⌥⇧; none of these are.)
struct Shortcut {
    let keyCode: UInt32
    let modifiers: UInt32

    static let cmd = UInt32(cmdKey), opt = UInt32(optionKey)
    static let ctrl = UInt32(controlKey), shift = UInt32(shiftKey)
    static let left = UInt32(kVK_LeftArrow), right = UInt32(kVK_RightArrow)
    static let up = UInt32(kVK_UpArrow), down = UInt32(kVK_DownArrow)

    /// Spectacle's classic default shortcuts.
    static let defaults: [Action: Shortcut] = [
        .leftHalf: .init(keyCode: left, modifiers: opt | cmd),
        .rightHalf: .init(keyCode: right, modifiers: opt | cmd),
        .topHalf: .init(keyCode: up, modifiers: opt | cmd),
        .bottomHalf: .init(keyCode: down, modifiers: opt | cmd),
        .upperLeft: .init(keyCode: left, modifiers: ctrl | cmd),
        .upperRight: .init(keyCode: right, modifiers: ctrl | cmd),
        .lowerLeft: .init(keyCode: left, modifiers: ctrl | shift | cmd),
        .lowerRight: .init(keyCode: right, modifiers: ctrl | shift | cmd),
        .center: .init(keyCode: UInt32(kVK_ANSI_C), modifiers: opt | cmd),
        .fullscreen: .init(keyCode: UInt32(kVK_ANSI_F), modifiers: opt | cmd),
        .nextThird: .init(keyCode: right, modifiers: ctrl | opt),
        .previousThird: .init(keyCode: left, modifiers: ctrl | opt),
        .nextDisplay: .init(keyCode: right, modifiers: ctrl | opt | cmd),
        .previousDisplay: .init(keyCode: left, modifiers: ctrl | opt | cmd),
        .larger: .init(keyCode: right, modifiers: ctrl | opt | shift),
        .smaller: .init(keyCode: left, modifiers: ctrl | opt | shift),
        .undo: .init(keyCode: UInt32(kVK_ANSI_Z), modifiers: opt | cmd),
        .redo: .init(keyCode: UInt32(kVK_ANSI_Z), modifiers: opt | shift | cmd),
    ]

    /// Key equivalent string, for showing the shortcut in the menu.
    var keyEquivalent: String {
        let scalar: Int
        switch Int(keyCode) {
        case kVK_LeftArrow: scalar = NSLeftArrowFunctionKey
        case kVK_RightArrow: scalar = NSRightArrowFunctionKey
        case kVK_UpArrow: scalar = NSUpArrowFunctionKey
        case kVK_DownArrow: scalar = NSDownArrowFunctionKey
        case kVK_ANSI_C: return "c"
        case kVK_ANSI_F: return "f"
        case kVK_ANSI_Z: return "z"
        default: return ""
        }
        return String(Character(UnicodeScalar(scalar)!))
    }

    var modifierFlags: NSEvent.ModifierFlags {
        var flags: NSEvent.ModifierFlags = []
        if modifiers & Self.cmd != 0 { flags.insert(.command) }
        if modifiers & Self.opt != 0 { flags.insert(.option) }
        if modifiers & Self.ctrl != 0 { flags.insert(.control) }
        if modifiers & Self.shift != 0 { flags.insert(.shift) }
        return flags
    }
}

final class HotKeyCenter {
    static let shared = HotKeyCenter()

    private var handlers: [UInt32: () -> Void] = [:]
    private var refs: [EventHotKeyRef] = []
    private var nextID: UInt32 = 1

    private init() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
            var hotKey = EventHotKeyID()
            let status = GetEventParameter(
                event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                nil, MemoryLayout<EventHotKeyID>.size, nil, &hotKey
            )
            if status == noErr { HotKeyCenter.shared.handlers[hotKey.id]?() }
            return noErr
        }, 1, &spec, nil, nil)
    }

    /// Returns false if the combo could not be registered (e.g. another app owns it).
    @discardableResult
    func register(_ shortcut: Shortcut, handler: @escaping () -> Void) -> Bool {
        let id = EventHotKeyID(signature: OSType(0x4353_4D54), id: nextID) // 'CSMT'
        var ref: EventHotKeyRef?
        let status = RegisterEventHotKey(shortcut.keyCode, shortcut.modifiers, id, GetApplicationEventTarget(), 0, &ref)
        guard status == noErr, let ref else { return false }
        refs.append(ref)
        handlers[nextID] = handler
        nextID += 1
        return true
    }
}
