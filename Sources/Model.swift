import AppKit

struct AppItem: Identifiable {
    let app: NSRunningApplication
    var id: pid_t { app.processIdentifier }
    var name: String { app.localizedName ?? app.bundleIdentifier ?? "?" }
    var key: String { app.bundleIdentifier ?? name }
    var isBackground: Bool { app.activationPolicy != .regular }
}

@MainActor
final class Model: ObservableObject {
    @Published var items: [AppItem] = []
    @Published var excludedItems: [AppItem] = []
    @Published var keep: Set<String> = []
    @Published var excluded: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "exclude") ?? [])
    @Published var search = ""
    @Published var status = ""
    @Published var hovered: String?
    @Published var memory: [pid_t: UInt64] = [:]
    /// Apps asked to quit that are still running a few seconds later — most likely a "save changes?" dialog.
    @Published var stillOpen: [AppItem] = []
    @Published var lastSession: [String] = UserDefaults.standard.stringArray(forKey: "lastSession") ?? [] {
        didSet { UserDefaults.standard.set(lastSession, forKey: "lastSession") }
    }

    private let p = Prefs.shared
    private let started = Date()
    private var lastActive: [pid_t: Date] = [:]
    private var memoryTimer: Timer?
    private let system: Set<String> = ["com.apple.finder", "com.apple.dock", "com.apple.systemuiserver",
                                       "com.apple.controlcenter", "com.apple.notificationcenterui", "com.apple.WindowManager"]

    init() {
        let nc = NSWorkspace.shared.notificationCenter
        for n in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            nc.addObserver(forName: n, object: nil, queue: .main) { [weak self] _ in MainActor.assumeIsolated { self?.refresh() } }
        }
        nc.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak self] n in
            if let app = n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication {
                let pid = app.processIdentifier
                MainActor.assumeIsolated { self?.lastActive[pid] = Date() }
            }
        }
        Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in MainActor.assumeIsolated { self?.autoQuitTick() } }
        if let id = p.activeProfile, let profile = p.profiles.first(where: { $0.id == id }) { keep = Set(profile.keep) }
        refresh()
    }

    // MARK: List

    func refresh() {
        let me = ProcessInfo.processInfo.processIdentifier
        let all = NSWorkspace.shared.runningApplications
            .filter { app in
                guard app.processIdentifier != me, !app.isTerminated, app.activationPolicy != .prohibited,
                      let path = app.bundleURL?.path, !path.hasPrefix("/System/") else { return false }
                return !system.contains(app.bundleIdentifier ?? "")
            }
            .map(AppItem.init)
        items = sort(all.filter { !excluded.contains($0.key) })
        excludedItems = all.filter { excluded.contains($0.key) }
        stillOpen = stillOpen.filter { !$0.app.isTerminated }
        updateMemory()
    }

    func sort(_ list: [AppItem]) -> [AppItem] {
        if p.sortByMemory {
            return list.sorted { (memory[$0.id] ?? 0) > (memory[$1.id] ?? 0) }
        }
        return list.sorted { ($0.isBackground ? 1 : 0, $0.name.lowercased()) < ($1.isBackground ? 1 : 0, $1.name.lowercased()) }
    }

    func updateMemory() {
        var bundles: [pid_t: String] = [:]
        for item in items + excludedItems { if let path = item.app.bundleURL?.path { bundles[item.id] = path } }
        let paths = bundles
        Task {
            let result = await Task.detached(priority: .utility) { Memory.footprints(bundles: paths) }.value
            memory = result
            if p.sortByMemory { items = sort(items) }
        }
    }

    /// Memory is only polled while the window is on screen.
    func setWindowVisible(_ visible: Bool) {
        memoryTimer?.invalidate()
        memoryTimer = visible ? Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in MainActor.assumeIsolated { self?.updateMemory() } } : nil
    }

    var visible: [AppItem] {
        search.isEmpty ? items : items.filter { $0.name.localizedCaseInsensitiveContains(search) }
    }
    var toQuit: [AppItem] { items.filter { !keep.contains($0.key) } }
    var totalToQuitMemory: UInt64 { toQuit.reduce(0) { $0 + (memory[$1.id] ?? 0) } }

    // MARK: Selection

    func toggle(_ item: AppItem) {
        if keep.contains(item.key) { keep.remove(item.key) } else { keep.insert(item.key) }
    }
    func checkAll() { keep.removeAll(); p.activeProfile = nil }
    func uncheckAll() { keep = Set(items.map(\.key)); p.activeProfile = nil }

    func setExcluded(_ item: AppItem, _ on: Bool) {
        if on { excluded.insert(item.key) } else { excluded.remove(item.key) }
        UserDefaults.standard.set(Array(excluded), forKey: "exclude")
        refresh()
    }

    // MARK: Profiles

    func apply(_ profile: Profile?) {
        p.activeProfile = profile?.id
        keep = Set(profile?.keep ?? [])
    }

    func saveProfile() {
        guard let name = Model.ask(L.t("profileName"), placeholder: L.t("profilePlaceholder")) else { return }
        let profile = Profile(name: name, keep: Array(keep))
        p.profiles.append(profile)
        p.activeProfile = profile.id
    }

    // MARK: Quit

    func quit(force: Bool) {
        let targets = toQuit
        guard !targets.isEmpty else { return }
        if force && p.confirmForce && !Model.confirmForce(count: targets.count) { return }

        let session = targets.filter { !$0.isBackground }.compactMap { $0.app.bundleURL?.path }
        if !session.isEmpty { lastSession = session }

        for t in targets { _ = force ? t.app.forceTerminate() : t.app.terminate() }
        status = L.f(force ? "statusForced" : "statusQuitting", targets.count)
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            self.stillOpen = force ? [] : targets.filter { !$0.app.isTerminated }
            self.refresh()
        }
    }

    func forceStillOpen() {
        stillOpen.forEach { _ = $0.app.forceTerminate() }
        stillOpen = []
    }

    func showStillOpen() {
        stillOpen.first?.app.activate()
    }

    func reopenLastSession() {
        let running = Set(NSWorkspace.shared.runningApplications.compactMap { $0.bundleURL?.path })
        let cfg = NSWorkspace.OpenConfiguration()
        cfg.activates = false
        for path in lastSession where !running.contains(path) {
            NSWorkspace.shared.openApplication(at: URL(fileURLWithPath: path), configuration: cfg)
        }
        lastSession = []
        status = ""
    }

    // MARK: Auto-quit

    /// Quits regular apps that have not been in front for longer than their limit.
    /// Always-excluded apps and background apps are never touched; apps are asked to quit
    /// politely, so an app with unsaved documents shows its own save dialog.
    private func autoQuitTick() {
        guard p.autoQuit else { return }
        refresh()
        let front = NSWorkspace.shared.frontmostApplication?.processIdentifier
        let now = Date()
        for item in items where !item.isBackground && item.id != front {
            let hours = p.autoQuitHours(for: item.key)
            guard hours > 0 else { continue }
            let since = lastActive[item.id] ?? max(item.app.launchDate ?? started, started)
            if now.timeIntervalSince(since) > Double(hours) * 3600 {
                item.app.terminate()
                lastActive[item.id] = now // don't retry every minute if the app refuses
            }
        }
    }

    // MARK: Dialogs

    static func confirmForce(count: Int) -> Bool {
        let alert = NSAlert()
        alert.messageText = L.f("forceTitle", count)
        alert.informativeText = L.t("forceText")
        alert.alertStyle = .warning
        alert.addButton(withTitle: L.t("force"))
        alert.addButton(withTitle: L.t("cancel"))
        alert.showsSuppressionButton = true
        alert.suppressionButton?.title = L.t("dontAskAgain")
        let ok = alert.runModal() == .alertFirstButtonReturn
        if ok && alert.suppressionButton?.state == .on { Prefs.shared.confirmForce = false }
        return ok
    }

    static func ask(_ title: String, placeholder: String) -> String? {
        let alert = NSAlert()
        alert.messageText = title
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 240, height: 24))
        field.placeholderString = placeholder
        alert.accessoryView = field
        alert.addButton(withTitle: L.t("save"))
        alert.addButton(withTitle: L.t("cancel"))
        alert.window.initialFirstResponder = field
        guard alert.runModal() == .alertFirstButtonReturn else { return nil }
        let name = field.stringValue.trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? nil : name
    }
}
