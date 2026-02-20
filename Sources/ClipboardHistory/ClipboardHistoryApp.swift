import SwiftUI
import KeyboardShortcuts
import ServiceManagement

@main
struct ClipboardHistoryApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    
    var statusBarItem: NSStatusItem!
    var popover: NSPopover!
    var clipboardManager: ClipboardManager!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon
        NSApp.setActivationPolicy(.accessory)
        
        // Initialize managers
        clipboardManager = ClipboardManager()
        
        // Setup default launch at login
        if !UserDefaults.standard.bool(forKey: "hasRunBefore") {
            UserDefaults.standard.set(true, forKey: "hasRunBefore")
            setLaunchAtLogin(enabled: true)
        }
        
        // Setup Status Bar Item
        statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusBarItem.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard History")
            button.action = #selector(togglePopover(_:))
        }
        
        // Setup Popover
        popover = NSPopover()
        popover.contentSize = NSSize(width: 350, height: 450)
        popover.behavior = .transient
        let contentView = ContentView(clipboardManager: clipboardManager, appDelegate: self)
        popover.contentViewController = NSHostingController(rootView: contentView)
        
        // Setup Global Shortcut
        KeyboardShortcuts.onKeyDown(for: .toggleHistory) { [weak self] in
            self?.togglePopover(nil)
        }
    }
    
    @objc func togglePopover(_ sender: AnyObject?) {
        if let button = statusBarItem.button {
            if popover.isShown {
                popover.performClose(sender)
            } else {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: NSRectEdge.minY)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
    
    var isLaunchAtLoginEnabled: Bool {
        return SMAppService.mainApp.status == .enabled
    }
    
    func setLaunchAtLogin(enabled: Bool) {
        do {
            if enabled {
                if SMAppService.mainApp.status == .enabled { return }
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Failed to toggle Launch at Login: \(error)")
        }
    }
}

// Global Shortcuts definition
extension KeyboardShortcuts.Name {
    static let toggleHistory = Self("toggleHistory", default: .init(.v, modifiers: [.command, .shift]))
}
