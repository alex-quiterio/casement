import CasementCore
import SwiftUI

/// The menu bar panel: a grid of layout tiles, grouped, with live status.
struct PanelView: View {
    @EnvironmentObject private var state: AppState

    private let sections: [(String, [Action])] = [
        ("Halves", [.leftHalf, .rightHalf, .topHalf, .bottomHalf]),
        ("Corners", [.upperLeft, .upperRight, .lowerLeft, .lowerRight]),
        ("Fit", [.fullscreen, .center, .larger, .smaller]),
        ("Thirds & Displays", [.previousThird, .nextThird, .previousDisplay, .nextDisplay]),
        ("History", [.undo, .redo]),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            if !state.isTrusted { permissionBanner }
            ForEach(sections, id: \.0) { title, actions in
                section(title, actions)
            }
            Divider().opacity(0.5)
            footer
        }
        .padding(16)
        .frame(width: 372)
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Theme.glow)
                Image(systemName: "rectangle.split.2x1.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 30, height: 30)
            .shadow(color: .purple.opacity(0.35), radius: 6, y: 2)

            VStack(alignment: .leading, spacing: 1) {
                Text("Casement").font(.system(size: 15, weight: .bold, design: .rounded))
                Text("Window layouts at your fingertips")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            StatusPill(ok: state.isTrusted)
        }
    }

    private var permissionBanner: some View {
        Button(action: state.openAccessibilitySettings) {
            HStack(spacing: 10) {
                Image(systemName: "hand.raised.fill").foregroundStyle(.orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Allow Accessibility access").font(.system(size: 12, weight: .semibold))
                    Text("Casement needs it to move windows. Click to open Settings.")
                        .font(.system(size: 11)).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "arrow.up.forward.app").foregroundStyle(.secondary)
            }
            .padding(10)
            .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func section(_ title: String, _ actions: [Action]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .tracking(0.8)
                .foregroundStyle(.secondary)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                ForEach(actions, id: \.self) { action in
                    Tile(action: action,
                         isLast: state.lastAction == action,
                         isTaken: state.unavailable.contains(action)) {
                        NSApp.keyWindow?.close() // dismiss the panel first
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { state.run(action) }
                    }
                }
            }
        }
    }

    private var footer: some View {
        HStack {
            Toggle(isOn: Binding(get: { state.launchAtLogin }, set: state.setLaunchAtLogin)) {
                Text("Launch at login").font(.system(size: 12))
            }
            .toggleStyle(.switch)
            .controlSize(.mini)
            Spacer()
            Button("Quit") { NSApp.terminate(nil) }
                .buttonStyle(.borderless)
                .font(.system(size: 12))
                .keyboardShortcut("q")
        }
    }
}

private struct Tile: View {
    let action: Action
    let isLast: Bool
    let isTaken: Bool
    let run: () -> Void
    @StateObject private var hover = HoverState()
    private var hovering: Bool { hover.on }

    var body: some View {
        Button(action: run) {
            VStack(spacing: 6) {
                MiniScreen(action: action)
                Text(action.shortTitle)
                    .font(.system(size: 10.5, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(isTaken ? "in use" : action.shortcutLabel)
                    .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(isTaken ? .orange : .secondary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1.5)
                    .background(.primary.opacity(0.07), in: Capsule())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(.primary.opacity(hovering ? 0.10 : 0.04))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(isLast ? AnyShapeStyle(Theme.glow) : AnyShapeStyle(.clear), lineWidth: 1.2)
            }
            .scaleEffect(hovering ? 1.03 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: hovering)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover.on = $0 }
        .help("\(action.title)  \(action.shortcutLabel)")
    }
}

private struct StatusPill: View {
    let ok: Bool
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(ok ? .green : .orange).frame(width: 6, height: 6)
                .shadow(color: ok ? .green : .orange, radius: 3)
            Text(ok ? "Active" : "Needs access").font(.system(size: 10.5, weight: .medium))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.primary.opacity(0.06), in: Capsule())
    }
}

/// Plain ObservableObject instead of @State: @State is a macro on newer SDKs
/// and the Command Line Tools ship without SwiftUI's macro plugin.
private final class HoverState: ObservableObject {
    @Published var on = false
}
