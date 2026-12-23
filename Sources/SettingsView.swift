import SwiftUI
import AppKit

@MainActor
final class RecorderState: ObservableObject {
    @Published var recording = false
    private var monitor: Any?

    func start(requireModifier: Bool, onCapture: @escaping (Shortcut?) -> Void) {
        HotKey.shared.unregisterAll() // otherwise a current global shortcut fires instead of being recorded
        recording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
            let code = e.keyCode, chars = e.charactersIgnoringModifiers?.lowercased() ?? "", flags = e.modifierFlags
            let consumed = MainActor.assumeIsolated { () -> Bool in
                guard let self else { return false }
                let s = Shortcut(keyCode: code, chars: chars, mods: flags)
                if s.mods == 0 && code == 53 { self.stop(); return true }                    // Esc: cancel
                if s.mods == 0 && code == 51 { onCapture(nil); self.stop(); return true }    // ⌫: remove
                if requireModifier && s.mods == 0 { NSSound.beep(); return true }
                onCapture(s)
                self.stop()
                return true
            }
            return consumed ? nil : e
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
    @Environment(\.accent) private var accent
    @StateObject private var r = RecorderState()

    var body: some View {
        HStack(spacing: 6) {
            Button {
                if r.recording { r.stop() } else { r.start(requireModifier: action.isGlobal) { p.set(action, $0) } }
            } label: {
                Text(r.recording ? L.t("typeShortcut") : (p.shortcut(action)?.display ?? L.t("none")))
                    .frame(minWidth: 110)
                    .foregroundStyle(r.recording ? AnyShapeStyle(accent) : (p.shortcut(action) == nil ? AnyShapeStyle(.secondary) : AnyShapeStyle(.primary)))
            }
            Button { p.reset(action) } label: { Image(systemName: "arrow.uturn.backward") }
                .buttonStyle(.borderless)
                .help(L.t("reset"))
                .disabled(p.isDefault(action))
        }
        .onDisappear { if r.recording { r.stop() } }
    }
}

enum SectionReglages: String, CaseIterable, Identifiable {
    case general, appearance, shortcuts, autoQuit, profiles, updates
    var id: Self { self }
    @MainActor var nom: String { L.t(self == .autoQuit ? "autoQuitMenu" : self == .appearance ? "appearance" : rawValue) }
    var symbole: String {
        switch self {
        case .general: "gearshape"
        case .appearance: "paintbrush"
        case .shortcuts: "keyboard"
        case .autoQuit: "timer"
        case .profiles: "person.2"
        case .updates: "icloud.and.arrow.down"
        }
    }

    /// `--settings <section>` ouvre directement une section.
    static var demandee: SectionReglages {
        CommandLine.arguments.drop { $0 != "--settings" }.dropFirst().first.flatMap(SectionReglages.init) ?? .general
    }
}

/// Disposition commune des apps de Fab : barre latérale à gauche, page titrée à droite.
struct SettingsView: View {
    @ObservedObject var p = Prefs.shared
    @State private var section: SectionReglages
    private let checkUpdates: () -> Void

    init(section: SectionReglages = .demandee, checkUpdates: @escaping () -> Void = {}) {
        _section = State(initialValue: section)
        self.checkUpdates = checkUpdates
    }

    var body: some View {
        NavigationSplitView {
            List(SectionReglages.allCases, selection: Binding<SectionReglages?>(get: { section }, set: { section = $0 ?? section })) { s in
                Label(s.nom, systemImage: s.symbole).tag(s)
            }
            .fond(barre: true)
            .toolbar(removing: .sidebarToggle)
            .navigationSplitViewColumnWidth(min: 190, ideal: 190, max: 190)
        } detail: {
            page
                // Le fond du thème monte jusque sous le titre : pas de bande blanche.
                .fond()
                .toolbarBackgroundVisibility(.hidden, for: .windowToolbar)
                .navigationTitle(section.nom)
        }
        .habillage(reglages: true)
        .frame(width: 860, height: 620)
    }

    @ViewBuilder var page: some View {
        switch section {
        case .general: general
        case .appearance: PageApparence()
        case .shortcuts: shortcuts
        case .autoQuit: autoQuit
        case .profiles: profiles
        case .updates: updates
        }
    }

    var general: some View {
        Form {
            Section {
                Picker(L.t("language"), selection: $p.language) {
                    Text(L.t("system")).tag("system")
                    Text("Français").tag("fr")
                    Text("English").tag("en")
                }
            } header: { Titre(L.t("language")) }
            Section { Toggle(L.t("menuBar"), isOn: $p.menuBar) } header: { Titre(L.t("menuBarTitle")) }
            Section {
                Toggle(L.t("hideDock"), isOn: $p.hideDock).disabled(!p.menuBar)
            } footer: { Explication(L.t("hideDockHelp")) }
            Section { Toggle(L.t("launchAtLogin"), isOn: $p.launchAtLogin) } header: { Titre(L.t("startup")) }
            Section { Toggle(L.t("confirmForce"), isOn: $p.confirmForce) } header: { Titre(L.t("safety")) }
        }
        .formStyle(.grouped)
    }

    var shortcuts: some View {
        Form {
            ForEach(Action.allCases) { a in
                Section {
                    LabeledContent(L.t("action.\(a.rawValue)")) { RecorderButton(action: a) }
                } header: {
                    if a == Action.allCases.first { Titre(L.t("shortcuts")) }
                }
            }
            Section {
                Button(L.t("resetAll")) { p.resetAll() }
            } footer: { Explication(L.t("recorderHelp")) }
        }
        .formStyle(.grouped)
    }

    var autoQuit: some View {
        Form {
            Section { Toggle(L.t("autoQuitEnable"), isOn: $p.autoQuit) } header: { Titre(L.t("autoQuitMenu")) }
            Section {
                Picker(L.t("autoQuitAfter"), selection: $p.autoQuitHours) {
                    ForEach(autoQuitChoices, id: \.self) { Text(L.f("hoursN", $0)).tag($0) }
                }
                .disabled(!p.autoQuit)
            } footer: { Explication(L.t("autoQuitHelp")) }
            if p.autoQuitRules.isEmpty {
                Section { Text(L.t("noRules")).foregroundStyle(.secondary) } header: { Titre(L.t("rules")) }
            }
            ForEach(p.autoQuitRules.keys.sorted(), id: \.self) { key in
                Section {
                    LabeledContent(appName(key)) {
                        HStack {
                            Picker("", selection: Binding(get: { p.autoQuitRules[key] ?? 0 }, set: { p.setRule(key, $0) })) {
                                Text(L.t("never")).tag(0)
                                ForEach(autoQuitChoices, id: \.self) { Text(L.f("hoursN", $0)).tag($0) }
                            }
                            .labelsHidden().fixedSize()
                            Button { p.setRule(key, nil) } label: { Image(systemName: "trash") }
                                .buttonStyle(.borderless).accessibilityLabel(L.t("remove"))
                        }
                    }
                } header: {
                    if key == p.autoQuitRules.keys.sorted().first { Titre(L.t("rules")) }
                }
            }
        }
        .formStyle(.grouped)
    }

    var profiles: some View {
        Form {
            if p.profiles.isEmpty {
                Section { Text(L.t("noProfiles")).foregroundStyle(.secondary) }
                    header: { Titre(L.t("profiles")) } footer: { Explication(L.t("profilesHelp")) }
            }
            ForEach($p.profiles) { $profile in
                Section {
                    HStack {
                        TextField("", text: $profile.name).labelsHidden()
                        Text(L.f("keepsN", profile.keep.count)).taille(11).foregroundStyle(.secondary)
                        Button { p.profiles.removeAll { $0.id == profile.id } } label: { Image(systemName: "trash") }
                            .buttonStyle(.borderless).accessibilityLabel(L.t("delete"))
                    }
                } header: {
                    if profile.id == p.profiles.first?.id { Titre(L.t("profiles")) }
                } footer: {
                    if profile.id == p.profiles.last?.id { Explication(L.t("profilesHelp")) }
                }
            }
        }
        .formStyle(.grouped)
    }

    var updates: some View {
        Form {
            Section { Toggle(L.t("autoUpdate"), isOn: $p.autoUpdate) } header: { Titre(L.t("updates")) }
            Section {
                LabeledContent(L.t("version") + " " + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")) {
                    Button(L.t("checkUpdates"), action: checkUpdates)
                }
            }
        }
        .formStyle(.grouped)
    }

    func appName(_ bundleID: String) -> String {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return bundleID }
        return FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: "")
    }
}
