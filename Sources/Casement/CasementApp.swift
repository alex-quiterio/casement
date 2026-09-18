import AppKit
import CasementCore
import ServiceManagement
import SwiftUI

@main
struct CasementApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            PanelView()
                .environmentObject(state)
        } label: {
            Image(systemName: "rectangle.split.2x1.fill")
        }
        .menuBarExtraStyle(.window)
    }
}

/// App-wide state: shortcuts, permissions, login item, and the window mover.
@MainActor
final class AppState: ObservableObject {
    @Published private(set) var isTrusted = Permissions.isTrusted(prompt: false)
    @Published private(set) var launchAtLogin = SMAppService.mainApp.status == .enabled
    @Published private(set) var unavailable: Set<Action> = []
    @Published private(set) var lastAction: Action?

    private let mover = WindowMover()
    private let hud = HUD()
    private var trustTimer: Timer?

    init() {
        AppTracker.shared.start()
        for action in Action.allCases {
            guard let shortcut = Shortcut.defaults[action] else { continue }
            let ok = HotKeyCenter.shared.register(shortcut) { [weak self] in
                Task { @MainActor in self?.run(action) }
            }
            if !ok { unavailable.insert(action) }
        }
        if !isTrusted {
            _ = Permissions.isTrusted(prompt: true)
            watchTrust()
        }
    }

    func run(_ action: Action) {
        guard Permissions.isTrusted(prompt: true) else { watchTrust(); return }
        isTrusted = true
        if mover.perform(action) {
            lastAction = action
            hud.flash(action)
        } else {
            NSSound.beep()
        }
    }

    func openAccessibilitySettings() {
        _ = Permissions.isTrusted(prompt: true)
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
        watchTrust()
    }

    func setLaunchAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            NSLog("Casement: launch at login failed: \(error)")
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }

    /// Polls until the user flips the Accessibility switch, then stops.
    private func watchTrust() {
        guard trustTimer == nil else { return }
        trustTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self else { return timer.invalidate() }
                self.isTrusted = Permissions.isTrusted(prompt: false)
                if self.isTrusted { timer.invalidate(); self.trustTimer = nil }
            }
        }
    }
}

/// Remembers the last app the user was in, so clicking a tile in Casement's
/// own panel still moves *their* window, not Casement's.
final class AppTracker {
    static let shared = AppTracker()
    private(set) var lastExternalPID: pid_t?

    func start() {
        lastExternalPID = NSWorkspace.shared.frontmostApplication.flatMap(external)?.processIdentifier
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard let self,
                  let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  let app = self.external(app) else { return }
            self.lastExternalPID = app.processIdentifier
        }
    }

    private func external(_ app: NSRunningApplication) -> NSRunningApplication? {
        app.processIdentifier == ProcessInfo.processInfo.processIdentifier ? nil : app
    }
}
