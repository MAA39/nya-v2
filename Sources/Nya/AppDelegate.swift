import AppKit
import NyaCore

/// Application lifecycle: creates the status item, wires the pet animator
/// to the app monitor, and owns the menu.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Background-only (no Dock icon)
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "🐱"

        // TODO: wire PetAnimator + FocusStateMapper + AppMonitor
    }
}
