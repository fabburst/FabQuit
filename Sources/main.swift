import SwiftUI
import AppKit
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = Model()
    let prefs = Prefs.shared
    var window: NSWindow!
    var settingsWindow: NSWindow?
    var statusItem: NSStatusItem?
    var bag: AnyCancellable?

    func applicationDidFinishLaunching(_ n: Notification) {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 560),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                          backing: .buffered, defer: false)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: ContentView(m: model))
        window.setFrameAutosaveName("main")
        if !window.setFrameUsingName("main") { window.center() }

        HotKey.shared.action = { [weak self] in self?.show() }
        applyPrefs()
        // objectWillChange fires before the value is stored, so apply on the next runloop turn
        bag = prefs.objectWillChange.sink { [weak self] in DispatchQueue.main.async { self?.applyPrefs() } }

        if !prefs.dockHidden { show() }
        if CommandLine.arguments.contains("--settings") { openSettings() }
    }

    func applyPrefs() {
        NSApp.appearance = switch prefs.appearance {
        case "light": NSAppearance(named: .aqua)
        case "dark": NSAppearance(named: .darkAqua)
        default: nil
        }

        let policy: NSApplication.ActivationPolicy = prefs.dockHidden ? .accessory : .regular
        if NSApp.activationPolicy() != policy {
            NSApp.setActivationPolicy(policy)
            // Changing policy deactivates the app; bring the visible windows back.
            DispatchQueue.main.async {
                NSApp.activate(ignoringOtherApps: true)
                (self.settingsWindow?.isVisible == true ? self.settingsWindow : self.window)?.makeKeyAndOrderFront(nil)
            }
        }

        if prefs.menuBar {
            if statusItem == nil {
                statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
                statusItem?.button?.image = NSImage(systemSymbolName: "power", accessibilityDescription: "QuitAll")
            }
            statusItem?.menu = statusMenu()
        } else if let item = statusItem {
            NSStatusBar.system.removeStatusItem(item)
            statusItem = nil
        }

        buildMainMenu()
        settingsWindow?.title = L.t("settingsTitle")
        HotKey.shared.register(prefs.shortcut(.open))
    }

    @objc func show() {
        model.refresh()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    @objc func quitNow() { model.quit(force: false) }

    @objc func openSettings() {
        if settingsWindow == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 420),
                             styleMask: [.titled, .closable], backing: .buffered, defer: false)
            w.isReleasedWhenClosed = false
            w.contentView = NSHostingView(rootView: SettingsView())
            w.title = L.t("settingsTitle")
            w.center()
            settingsWindow = w
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows: Bool) -> Bool { show(); return true }
    func applicationDidBecomeActive(_ n: Notification) { model.refresh() }

    func statusMenu() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(item(L.t("open"), #selector(show)))
        menu.addItem(item(L.t("quitNow"), #selector(quitNow)))
        menu.addItem(.separator())
        menu.addItem(item(L.t("settings"), #selector(openSettings), ","))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: L.t("quitApp"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        return menu
    }

    func item(_ title: String, _ sel: Selector, _ key: String = "") -> NSMenuItem {
        let i = NSMenuItem(title: title, action: sel, keyEquivalent: key)
        i.target = self
        return i
    }

    func buildMainMenu() {
        let main = NSMenu()
        func sub(_ title: String, _ items: [NSMenuItem]) {
            let top = NSMenuItem(); let m = NSMenu(title: title)
            items.forEach(m.addItem); top.submenu = m; main.addItem(top)
        }
        sub("QuitAll", [
            NSMenuItem(title: L.t("about"), action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: ""),
            .separator(),
            item(L.t("settings"), #selector(openSettings), ","),
            .separator(),
            NSMenuItem(title: L.t("hide"), action: #selector(NSApplication.hide(_:)), keyEquivalent: "h"),
            NSMenuItem(title: L.t("quitApp"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"),
        ])
        sub(L.t("edit"), [
            NSMenuItem(title: L.t("cut"), action: #selector(NSText.cut(_:)), keyEquivalent: "x"),
            NSMenuItem(title: L.t("copy"), action: #selector(NSText.copy(_:)), keyEquivalent: "c"),
            NSMenuItem(title: L.t("paste"), action: #selector(NSText.paste(_:)), keyEquivalent: "v"),
        ])
        sub(L.t("window"), [
            NSMenuItem(title: L.t("close"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w"),
        ])
        NSApp.mainMenu = main
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
