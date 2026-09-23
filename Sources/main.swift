import SwiftUI
import AppKit
import Combine
import Sparkle

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let prefs = Prefs.shared
    lazy var model = Model()
    let updater = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)
    var window: NSWindow!
    var settingsWindow: NSWindow?
    var statusItem: NSStatusItem?
    var bag: AnyCancellable?
    var iconAccent: String?

    func applicationDidFinishLaunching(_ n: Notification) {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 420, height: 580),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                          backing: .buffered, defer: false)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: ContentView(m: model, openSettings: { [weak self] in self?.openSettings() }))
        window.setFrameAutosaveName("main")
        if !window.setFrameUsingName("main") { window.center() }
        NotificationCenter.default.addObserver(forName: NSWindow.didChangeOcclusionStateNotification, object: window, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.model.setWindowVisible(self.window.occlusionState.contains(.visible))
        }

        HotKey.shared.actions = [
            .open: { [weak self] in self?.show() },
            .quickQuit: { [weak self] in self?.quickQuit() },
        ]
        applyPrefs()
        // objectWillChange fires before the value is stored, so apply on the next runloop turn
        bag = prefs.objectWillChange.sink { [weak self] in DispatchQueue.main.async { self?.applyPrefs() } }

        // Opened at login or in menu-bar-only mode: stay out of the way.
        if !prefs.dockHidden && !isLoginLaunch { show() }
        if CommandLine.arguments.contains("--settings") { openSettings() }
    }

    var isLoginLaunch: Bool {
        NSAppleEventManager.shared().currentAppleEvent?.paramDescriptor(forKeyword: keyAELaunchedAsLogInItem) != nil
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

        let accent = prefs.tintIcon ? prefs.accent : "default"
        if accent != iconAccent {
            iconAccent = accent
            NSApp.applicationIconImage = prefs.tintIcon ? IconRenderer.image(accent: prefs.accentNSColor) : nil
        }

        if prefs.menuBar {
            if statusItem == nil {
                statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
                statusItem?.button?.image = NSImage(systemSymbolName: "power", accessibilityDescription: "FabQuit")
                let menu = NSMenu()
                menu.delegate = self
                statusItem?.menu = menu
            }
        } else if let item = statusItem {
            NSStatusBar.system.removeStatusItem(item)
            statusItem = nil
        }

        updater.updater.automaticallyChecksForUpdates = prefs.autoUpdate
        buildMainMenu()
        settingsWindow?.title = L.t("settingsTitle")
        HotKey.shared.registerAll()
    }

    // MARK: Actions

    @objc func show() {
        model.refresh()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    @objc func quickQuit() {
        model.refresh()
        model.quit(force: false)
    }

    @objc func quitWithProfile(_ sender: NSMenuItem) {
        guard let profile = prefs.profiles.first(where: { $0.id.uuidString == sender.representedObject as? String }) else { return }
        model.refresh()
        model.apply(profile)
        model.quit(force: false)
    }

    @objc func reopen() { model.reopenLastSession() }

    @objc func checkForUpdates() { updater.checkForUpdates(nil) }

    @objc func openSettings() {
        if settingsWindow == nil {
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 540, height: 540),
                             styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
            w.isReleasedWhenClosed = false
            w.titlebarAppearsTransparent = true
            w.titleVisibility = .hidden
            w.contentView = NSHostingView(rootView: SettingsView(checkUpdates: { [weak self] in self?.checkForUpdates() }))
            w.title = L.t("settingsTitle")
            w.center()
            settingsWindow = w
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows: Bool) -> Bool { show(); return true }
    func applicationDidBecomeActive(_ n: Notification) { model.refresh() }

    // MARK: Menus

    /// The status menu is rebuilt each time it opens so counts, profiles and the session stay current.
    func menuNeedsUpdate(_ menu: NSMenu) {
        model.refresh()
        menu.removeAllItems()
        menu.addItem(item(L.t("open"), #selector(show), shortcut: prefs.shortcut(.open)))
        let quit = item("\(L.t("quitNow")) (\(model.toQuit.count))", #selector(quickQuit), shortcut: prefs.shortcut(.quickQuit))
        quit.isEnabled = !model.toQuit.isEmpty
        menu.addItem(quit)
        if !prefs.profiles.isEmpty {
            let sub = NSMenu()
            for profile in prefs.profiles {
                let i = item(profile.name, #selector(quitWithProfile(_:)))
                i.representedObject = profile.id.uuidString
                sub.addItem(i)
            }
            let parent = NSMenuItem(title: L.t("quitWithProfile"), action: nil, keyEquivalent: "")
            parent.submenu = sub
            menu.addItem(parent)
        }
        if !model.lastSession.isEmpty {
            menu.addItem(item("\(L.t("reopenSession")) (\(model.lastSession.count))", #selector(reopen)))
        }
        menu.addItem(.separator())
        menu.addItem(item(L.t("settings"), #selector(openSettings), key: ","))
        menu.addItem(item(L.t("checkUpdates"), #selector(checkForUpdates)))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: L.t("quitApp"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    func item(_ title: String, _ sel: Selector, key: String = "", shortcut: Shortcut? = nil) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: sel, keyEquivalent: shortcut?.chars ?? key)
        if let shortcut { i.keyEquivalentModifierMask = shortcut.flags }
        i.target = self
        return i
    }

    func buildMainMenu() {
        let main = NSMenu()
        func sub(_ title: String, _ items: [NSMenuItem]) {
            let top = NSMenuItem(); let m = NSMenu(title: title)
            items.forEach(m.addItem); top.submenu = m; main.addItem(top)
        }
        sub("FabQuit", [
            NSMenuItem(title: L.t("about"), action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: ""),
            item(L.t("checkUpdates"), #selector(checkForUpdates)),
            .separator(),
            item(L.t("settings"), #selector(openSettings), key: ","),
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
