import AppKit

struct AppItem: Identifiable {
    let app: NSRunningApplication
    var id: pid_t { app.processIdentifier }
    var name: String { app.localizedName ?? app.bundleIdentifier ?? "?" }
    var key: String { app.bundleIdentifier ?? name }
    var isBackground: Bool { app.activationPolicy != .regular }
}

final class Model: ObservableObject {
    @Published var items: [AppItem] = []
    @Published var excludedItems: [AppItem] = []
    @Published var keep: Set<String> = []
    @Published var excluded: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "exclude") ?? [])
    @Published var search = ""
    @Published var status = ""
    @Published var hovered: String?

    private let system: Set<String> = ["com.apple.finder", "com.apple.dock", "com.apple.systemuiserver",
                                       "com.apple.controlcenter", "com.apple.notificationcenterui", "com.apple.WindowManager"]

    init() {
        let nc = NSWorkspace.shared.notificationCenter
        for n in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            nc.addObserver(forName: n, object: nil, queue: .main) { [weak self] _ in self?.refresh() }
        }
        refresh()
    }

    func refresh() {
        let me = ProcessInfo.processInfo.processIdentifier
        let all = NSWorkspace.shared.runningApplications
            .filter { app in
                guard app.processIdentifier != me, !app.isTerminated, app.activationPolicy != .prohibited,
                      let path = app.bundleURL?.path, !path.hasPrefix("/System/") else { return false }
                return !system.contains(app.bundleIdentifier ?? "")
            }
            .map(AppItem.init)
            .sorted { ($0.isBackground ? 1 : 0, $0.name.lowercased()) < ($1.isBackground ? 1 : 0, $1.name.lowercased()) }
        items = all.filter { !excluded.contains($0.key) }
        excludedItems = all.filter { excluded.contains($0.key) }
    }

    var visible: [AppItem] {
        search.isEmpty ? items : items.filter { $0.name.localizedCaseInsensitiveContains(search) }
    }
    var toQuit: [AppItem] { items.filter { !keep.contains($0.key) } }

    func toggle(_ item: AppItem) {
        if keep.contains(item.key) { keep.remove(item.key) } else { keep.insert(item.key) }
    }
    func checkAll() { keep.removeAll() }
    func uncheckAll() { keep = Set(items.map(\.key)) }

    func setExcluded(_ item: AppItem, _ on: Bool) {
        if on { excluded.insert(item.key) } else { excluded.remove(item.key) }
        UserDefaults.standard.set(Array(excluded), forKey: "exclude")
        refresh()
    }

    func quit(force: Bool) {
        let targets = toQuit
        guard !targets.isEmpty else { return }
        for t in targets { _ = force ? t.app.forceTerminate() : t.app.terminate() }
        status = L.f(force ? "statusForced" : "statusQuitting", targets.count)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { self.refresh() }
    }
}
