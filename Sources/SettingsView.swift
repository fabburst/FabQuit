import SwiftUI
import AppKit

final class RecorderState: ObservableObject {
    @Published var recording = false
    private var monitor: Any?

    func start(requireModifier: Bool, onCapture: @escaping (Shortcut?) -> Void) {
        HotKey.shared.unregisterAll() // otherwise a current global shortcut fires instead of being recorded
        recording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
            guard let self else { return e }
            let s = Shortcut(keyCode: e.keyCode, chars: e.charactersIgnoringModifiers?.lowercased() ?? "", mods: e.modifierFlags)
            if s.mods == 0 && e.keyCode == 53 { self.stop(); return nil }                    // Esc: cancel
            if s.mods == 0 && e.keyCode == 51 { onCapture(nil); self.stop(); return nil }    // ⌫: remove
            if requireModifier && s.mods == 0 { NSSound.beep(); return nil }
            onCapture(s)
            self.stop()
            return nil
        }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        recording = false
        HotKey.shared.registerAll()
    }
}

struct RecorderButton: View {
    let action: Action
    @ObservedObject var p = Prefs.shared
    @StateObject private var r = RecorderState()

    var body: some View {
        HStack(spacing: 6) {
            Button {
                if r.recording { r.stop() } else { r.start(requireModifier: action.isGlobal) { p.set(action, $0) } }
            } label: {
                Text(r.recording ? L.t("typeShortcut") : (p.shortcut(action)?.display ?? L.t("none")))
                    .frame(minWidth: 110)
                    .foregroundStyle(r.recording ? p.accentColor : (p.shortcut(action) == nil ? .secondary : .primary))
            }
            Button { p.reset(action) } label: { Image(systemName: "arrow.uturn.backward") }
                .buttonStyle(.borderless)
                .help(L.t("reset"))
                .disabled(p.isDefault(action))
        }
    }
}

final class SettingsTab: ObservableObject {
    // `--settings <tab>` opens a given tab (handy for screenshots)
    @Published var tab = CommandLine.arguments.drop { $0 != "--settings" }.dropFirst().first ?? "general"
}

struct SettingsView: View {
    @ObservedObject var p = Prefs.shared
    @StateObject private var t = SettingsTab()
    var checkUpdates: () -> Void = {}

    let tabs: [(id: String, icon: String, title: String)] = [
        ("general", "gearshape", "general"), ("shortcuts", "keyboard", "shortcuts"),
        ("autoQuit", "timer", "autoQuitMenu"), ("profiles", "person.2", "profiles"),
    ]

    // A custom tab bar: the system TabView folds 4 tabs into an overflow menu at this width.
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 4) {
                ForEach(tabs, id: \.id) { tab in
                    VStack(spacing: 3) {
                        Image(systemName: tab.icon).font(.system(size: 17))
                        Text(L.t(tab.title)).font(.system(size: 11))
                    }
                    .frame(width: 96, height: 50)
                    .foregroundStyle(t.tab == tab.id ? p.accentColor : Color.secondary)
                    .background(RoundedRectangle(cornerRadius: 8).fill(t.tab == tab.id ? Color.primary.opacity(0.08) : .clear))
                    .contentShape(Rectangle())
                    .onTapGesture { t.tab = tab.id }
                }
            }
            .padding(.top, 30)
            Divider().padding(.top, 8)
            Group {
                switch t.tab {
                case "shortcuts": shortcuts
                case "autoQuit": autoQuit
                case "profiles": profiles
                default: general
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
        }
        .frame(width: 540, height: 540)
        .tint(p.accentColor)
    }

    var general: some View {
        Form {
            Section {
                Picker(L.t("language"), selection: $p.language) {
                    Text(L.t("system")).tag("system")
                    Text("Français").tag("fr")
                    Text("English").tag("en")
                }
                Picker(L.t("appearance"), selection: $p.appearance) {
                    Text(L.t("system")).tag("system")
                    Text(L.t("light")).tag("light")
                    Text(L.t("dark")).tag("dark")
                }
                .pickerStyle(.segmented)
                LabeledContent(L.t("accent")) {
                    HStack(spacing: 6) {
                        ForEach(accentColors, id: \.name) { c in
                            Circle().fill(c.color).frame(width: 18, height: 18)
                                .overlay(Circle().strokeBorder(Color.primary.opacity(p.accent == c.name ? 0.8 : 0), lineWidth: 2).padding(-3))
                                .onTapGesture { p.accent = c.name }
                                .help(L.t("color.\(c.name)"))
                        }
                    }
                    .padding(.vertical, 3)
                }
                Toggle(L.t("tintIcon"), isOn: $p.tintIcon)
            }
            Section {
                Toggle(L.t("menuBar"), isOn: $p.menuBar)
                Toggle(L.t("hideDock"), isOn: $p.hideDock)
                    .disabled(!p.menuBar)
                    .help(L.t("hideDockHelp"))
                Toggle(L.t("launchAtLogin"), isOn: $p.launchAtLogin)
                Toggle(L.t("confirmForce"), isOn: $p.confirmForce)
            }
            Section {
                Toggle(L.t("autoUpdate"), isOn: $p.autoUpdate)
                LabeledContent(L.t("version") + " " + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")) {
                    Button(L.t("checkUpdates"), action: checkUpdates)
                }
            }
        }
        .formStyle(.grouped)
    }

    var shortcuts: some View {
        Form {
            Section {
                ForEach(Action.allCases) { a in
                    LabeledContent(L.t("action.\(a.rawValue)")) { RecorderButton(action: a) }
                }
            } footer: {
                HStack {
                    Text(L.t("recorderHelp")).font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Button(L.t("resetAll")) { p.resetAll() }
                }
            }
        }
        .formStyle(.grouped)
    }

    var autoQuit: some View {
        Form {
            Section {
                Toggle(L.t("autoQuitEnable"), isOn: $p.autoQuit)
                Picker(L.t("autoQuitAfter"), selection: $p.autoQuitHours) {
                    ForEach(autoQuitChoices, id: \.self) { Text(L.f("hoursN", $0)).tag($0) }
                }
                .disabled(!p.autoQuit)
            } footer: {
                Text(L.t("autoQuitHelp")).font(.caption).foregroundStyle(.secondary)
            }
            Section(L.t("rules")) {
                if p.autoQuitRules.isEmpty {
                    Text(L.t("noRules")).foregroundStyle(.secondary)
                }
                ForEach(p.autoQuitRules.keys.sorted(), id: \.self) { key in
                    LabeledContent(appName(key)) {
                        HStack {
                            Picker("", selection: Binding(get: { p.autoQuitRules[key] ?? 0 }, set: { p.setRule(key, $0) })) {
                                Text(L.t("never")).tag(0)
                                ForEach(autoQuitChoices, id: \.self) { Text(L.f("hoursN", $0)).tag($0) }
                            }
                            .labelsHidden().fixedSize()
                            Button { p.setRule(key, nil) } label: { Image(systemName: "trash") }.buttonStyle(.borderless)
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    var profiles: some View {
        Form {
            Section {
                if p.profiles.isEmpty { Text(L.t("noProfiles")).foregroundStyle(.secondary) }
                ForEach($p.profiles) { $profile in
                    HStack {
                        TextField("", text: $profile.name).labelsHidden()
                        Text(L.f("keepsN", profile.keep.count)).font(.caption).foregroundStyle(.secondary)
                        Button { p.profiles.removeAll { $0.id == profile.id } } label: { Image(systemName: "trash") }
                            .buttonStyle(.borderless)
                    }
                }
            } footer: {
                Text(L.t("profilesHelp")).font(.caption).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }

    func appName(_ bundleID: String) -> String {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return bundleID }
        return FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
    }
}
