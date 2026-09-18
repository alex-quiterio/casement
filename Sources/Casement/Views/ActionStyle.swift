import CasementCore
import CoreGraphics
import SwiftUI

/// How each action is drawn: a lit region on a tiny screen, or a symbol.
enum Preview {
    case region(CGRect)          // normalized 0...1, top-left origin
    case thirds(forward: Bool)
    case symbol(String)
}

extension Action {
    var preview: Preview {
        switch self {
        case .leftHalf: .region(CGRect(x: 0, y: 0, width: 0.5, height: 1))
        case .rightHalf: .region(CGRect(x: 0.5, y: 0, width: 0.5, height: 1))
        case .topHalf: .region(CGRect(x: 0, y: 0, width: 1, height: 0.5))
        case .bottomHalf: .region(CGRect(x: 0, y: 0.5, width: 1, height: 0.5))
        case .upperLeft: .region(CGRect(x: 0, y: 0, width: 0.5, height: 0.5))
        case .upperRight: .region(CGRect(x: 0.5, y: 0, width: 0.5, height: 0.5))
        case .lowerLeft: .region(CGRect(x: 0, y: 0.5, width: 0.5, height: 0.5))
        case .lowerRight: .region(CGRect(x: 0.5, y: 0.5, width: 0.5, height: 0.5))
        case .center: .region(CGRect(x: 0.2, y: 0.18, width: 0.6, height: 0.64))
        case .fullscreen: .region(CGRect(x: 0, y: 0, width: 1, height: 1))
        case .nextThird: .thirds(forward: true)
        case .previousThird: .thirds(forward: false)
        case .nextDisplay: .symbol("arrow.right.to.line")
        case .previousDisplay: .symbol("arrow.left.to.line")
        case .larger: .symbol("arrow.up.left.and.arrow.down.right")
        case .smaller: .symbol("arrow.down.right.and.arrow.up.left")
        case .undo: .symbol("arrow.uturn.backward")
        case .redo: .symbol("arrow.uturn.forward")
        }
    }

    var shortTitle: String {
        switch self {
        case .leftHalf: "Left"
        case .rightHalf: "Right"
        case .topHalf: "Top"
        case .bottomHalf: "Bottom"
        case .upperLeft: "Top Left"
        case .upperRight: "Top Right"
        case .lowerLeft: "Bottom Left"
        case .lowerRight: "Bottom Right"
        case .center: "Center"
        case .fullscreen: "Fill"
        case .nextThird: "Next ⅓"
        case .previousThird: "Prev ⅓"
        case .nextDisplay: "Next Display"
        case .previousDisplay: "Prev Display"
        case .larger: "Larger"
        case .smaller: "Smaller"
        case .undo: "Undo"
        case .redo: "Redo"
        }
    }

    var shortcutLabel: String { Shortcut.defaults[self]?.label ?? "" }
}

extension Shortcut {
    /// "⌃⌥⇧⌘←", in Apple's modifier order.
    var label: String {
        var s = ""
        if modifiers & Self.ctrl != 0 { s += "⌃" }
        if modifiers & Self.opt != 0 { s += "⌥" }
        if modifiers & Self.shift != 0 { s += "⇧" }
        if modifiers & Self.cmd != 0 { s += "⌘" }
        switch keyCode {
        case Self.left: s += "←"
        case Self.right: s += "→"
        case Self.up: s += "↑"
        case Self.down: s += "↓"
        default: s += keyEquivalent.uppercased()
        }
        return s
    }
}

enum Theme {
    static let glow = LinearGradient(
        colors: [Color(red: 0.42, green: 0.36, blue: 1.0), Color(red: 0.16, green: 0.78, blue: 0.96)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

/// A miniature display with the action's target area lit.
struct MiniScreen: View {
    let action: Action
    var size = CGSize(width: 46, height: 30)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(.primary.opacity(0.06))
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .strokeBorder(.primary.opacity(0.22), lineWidth: 1)
            content.padding(2.5)
        }
        .frame(width: size.width, height: size.height)
    }

    @ViewBuilder private var content: some View {
        switch action.preview {
        case .region(let r):
            GeometryReader { geo in
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(Theme.glow)
                    .frame(width: geo.size.width * r.width - 1, height: geo.size.height * r.height - 1)
                    .offset(x: geo.size.width * r.minX + 0.5, y: geo.size.height * r.minY + 0.5)
                    .shadow(color: .cyan.opacity(0.35), radius: 3)
            }
        case .thirds(let forward):
            HStack(spacing: 1.5) {
                ForEach(0..<3) { i in
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(i == (forward ? 2 : 0) ? AnyShapeStyle(Theme.glow) : AnyShapeStyle(.primary.opacity(0.12)))
                }
            }
            .overlay {
                Image(systemName: forward ? "chevron.right" : "chevron.left")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(.secondary)
            }
        case .symbol(let name):
            Image(systemName: name)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.glow)
        }
    }
}
