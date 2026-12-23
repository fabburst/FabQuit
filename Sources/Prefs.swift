import AppKit
import SwiftUI
import ServiceManagement

enum Action: String, CaseIterable, Identifiable {
    case open, quickQuit, quit, force, reopen, checkAll, uncheckAll, refresh, search
    var id: String { rawValue }

    /// Global actions work from any app (Carbon hotkey) and must include a modifier.
    var isGlobal: Bool { self == .open || self == .quickQuit }

    var defaultShortcut: Shortcut {
        switch self {
        case .open: return Shortcut(keyCode: 12, chars: "q", mods: [.control, .option])
        case .quickQuit: return Shortcut(keyCode: 12, chars: "q", mods: [.control, .option, .shift])
        case .quit: return Shortcut(keyCode: 36, chars: "\r", mods: [])
        case .force: return Shortcut(keyCode: 36, chars: "\r", mods: [.command, .shift])
        case .reopen: return Shortcut(keyCode: 6, chars: "z", mods: [.command, .shift])
        case .checkAll: return Shortcut(keyCode: 0, chars: "a", mods: [.command])
        case .uncheckAll: return Shortcut(keyCode: 0, chars: "a", mods: [.command, .shift])
        case .refresh: return Shortcut(keyCode: 15, chars: "r", mods: [.command])
        case .search: return Shortcut(keyCode: 3, chars: "f", mods: [.command])
        }
    }
}

struct Shortcut: Codable, Equatable {
    var keyCode: UInt16
    var chars: String
    var mods: UInt

    init(keyCode: UInt16, chars: String, mods: NSEvent.ModifierFlags) {
        self.keyCode = keyCode
        self.chars = chars
        self.mods = mods.intersection([.command, .option, .control, .shift]).rawValue
    }

    var flags: NSEvent.ModifierFlags { NSEvent.ModifierFlags(rawValue: mods) }

    var display: String {
        var s = ""
        if flags.contains(.control) { s += "⌃" }
        if flags.contains(.option) { s += "⌥" }
        if flags.contains(.shift) { s += "⇧" }
        if flags.contains(.command) { s += "⌘" }
        let special: [UInt16: String] = [36: "↩", 53: "⎋", 49: "Space", 51: "⌫", 48: "⇥",
                                         123: "←", 124: "→", 125: "↓", 126: "↑",
                                         122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6",
                                         98: "F7", 100: "F8", 101: "F9", 109: "F10", 103: "F11", 111: "F12"]
        return s + (special[keyCode] ?? chars.uppercased())
    }

    var swiftUI: KeyboardShortcut? {
        guard let c = chars.first else { return nil }
        var m: EventModifiers = []
        if flags.contains(.command) { m.insert(.command) }
        if flags.contains(.option) { m.insert(.option) }
        if flags.contains(.control) { m.insert(.control) }
        if flags.contains(.shift) { m.insert(.shift) }
        return KeyboardShortcut(KeyEquivalent(c), modifiers: m)
    }
}

struct Profile: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var keep: [String]
}

let autoQuitChoices = [1, 2, 4, 8, 12, 24]

@MainActor
final class Prefs: ObservableObject {
    static let shared = Prefs()
    private let d = UserDefaults.standard

    @Published var language: String { didSet { d.set(language, forKey: "language") } }      // system | fr | en
    // Apparence (mêmes clés que les autres apps de Fab)
    @Published var mode: String { didSet { d.set(mode, forKey: "theme_mode") } }      // automatique | clair | sombre
    @Published var palette: String { didSet { d.set(palette, forKey: "theme_palette") } }
    @Published var accent: String { didSet { d.set(accent, forKey: "theme_accent") } }
    @Published var themes: [ThemePerso] { didSet { save(themes, "themes_perso") } }
    @Published var accents: [AccentPerso] { didSet { save(accents, "accents_perso") } }
    @Published var police: PoliceTexte { didSet { d.set(police.rawValue, forKey: "police_texte") } }
    @Published var taille: Double { didSet { d.set(taille, forKey: "taille_texte") } }
    @Published var tintIcon: Bool { didSet { d.set(tintIcon, forKey: "tintIcon") } }
    @Published var menuBar: Bool { didSet { d.set(menuBar, forKey: "menuBar") } }
    @Published var hideDock: Bool { didSet { d.set(hideDock, forKey: "hideDock") } }
    @Published var confirmForce: Bool { didSet { d.set(confirmForce, forKey: "confirmForce") } }
    @Published var sortByMemory: Bool { didSet { d.set(sortByMemory, forKey: "sortByMemory") } }
    @Published var autoUpdate: Bool { didSet { d.set(autoUpdate, forKey: "autoUpdate") } }
    @Published var launchAtLogin: Bool {
        didSet {
            guard launchAtLogin != (SMAppService.mainApp.status == .enabled) else { return }
            do {
                if launchAtLogin { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            } catch {
                NSSound.beep()
                Task { @MainActor in self.launchAtLogin = SMAppService.mainApp.status == .enabled }
            }
        }
    }

    // Auto-quit of idle apps
    @Published var autoQuit: Bool { didSet { d.set(autoQuit, forKey: "autoQuit") } }
    @Published var autoQuitHours: Int { didSet { d.set(autoQuitHours, forKey: "autoQuitHours") } }
    /// Per-app override in hours, keyed by bundle id; 0 = never.
    @Published var autoQuitRules: [String: Int] { didSet { d.set(autoQuitRules, forKey: "autoQuitRules") } }

    @Published var profiles: [Profile] { didSet { save(profiles, "profiles") } }
    @Published var activeProfile: UUID? { didSet { d.set(activeProfile?.uuidString, forKey: "activeProfile") } }

    @Published private(set) var shortcuts: [String: Shortcut] { didSet { save(shortcuts, "shortcuts") } }
    @Published private(set) var cleared: [String] { didSet { d.set(cleared, forKey: "clearedShortcuts") } }

    private init() {
        Prefs.migrateFromQuitAll()
        Prefs.reprendreApparence()
        d.register(defaults: ["language": "system", "tintIcon": true,
                              "confirmForce": true, "autoUpdate": true, "autoQuitHours": 4])
        language = d.string(forKey: "language")!
        mode = d.string(forKey: "theme_mode") ?? "automatique"
        palette = d.string(forKey: "theme_palette") ?? Palette.classique.rawValue
        accent = d.string(forKey: "theme_accent") ?? Accent.bleu.rawValue
        themes = Prefs.load("themes_perso") ?? []
        accents = Prefs.load("accents_perso") ?? []
        police = d.string(forKey: "police_texte").flatMap(PoliceTexte.init) ?? .systeme
        taille = Reprise.taille(d.object(forKey: "taille_texte") as? Double)
        tintIcon = d.bool(forKey: "tintIcon")
        menuBar = d.bool(forKey: "menuBar")
        hideDock = d.bool(forKey: "hideDock")
        confirmForce = d.bool(forKey: "confirmForce")
        sortByMemory = d.bool(forKey: "sortByMemory")
        autoUpdate = d.bool(forKey: "autoUpdate")
        launchAtLogin = SMAppService.mainApp.status == .enabled
        autoQuit = d.bool(forKey: "autoQuit")
        autoQuitHours = d.integer(forKey: "autoQuitHours")
        autoQuitRules = d.dictionary(forKey: "autoQuitRules") as? [String: Int] ?? [:]
        profiles = Prefs.load("profiles") ?? []
        activeProfile = d.string(forKey: "activeProfile").flatMap(UUID.init)
        shortcuts = Prefs.load("shortcuts") ?? [:]
        cleared = d.stringArray(forKey: "clearedShortcuts") ?? []
    }

    private func save<T: Encodable>(_ v: T, _ key: String) { d.set(try? JSONEncoder().encode(v), forKey: key) }
    private static func load<T: Decodable>(_ key: String) -> T? {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }

    /// v0.1 shipped as "QuitAll" with another bundle id: carry its settings over once.
    private static func migrateFromQuitAll() {
        let d = UserDefaults.standard
        guard !d.bool(forKey: "migratedFromQuitAll") else { return }
        d.set(true, forKey: "migratedFromQuitAll")
        guard let old = UserDefaults(suiteName: "io.github.fabburst.quitall") else { return }
        for key in ["exclude", "language", "appearance", "accent", "menuBar", "hideDock", "shortcuts"] {
            if let v = old.persistentDomain(forName: "io.github.fabburst.quitall")?[key] { d.set(v, forKey: key) }
        }
    }

    /// Reprend une fois les réglages `appearance` et `accent` de la version 0.2.
    private static func reprendreApparence() {
        let d = UserDefaults.standard
        guard d.object(forKey: "theme_mode") == nil else { return }
        let ancien = d.string(forKey: "accent")
        let r = Reprise.apparence(mode: d.string(forKey: "appearance"), accent: ancien)
        d.set(r.mode, forKey: "theme_mode")
        if ancien != nil { d.set(r.accent, forKey: "theme_accent") }
        if let perso = r.perso { d.set(try? JSONEncoder().encode([perso]), forKey: "accents_perso") }
    }

    /// La couleur de l'icône du Dock. nil : l'icône rouge d'origine, tant qu'aucun accent n'a été choisi.
    var couleurIcone: Int? {
        guard tintIcon, d.object(forKey: "theme_accent") != nil else { return nil }
        return Selection.accent(accent, perso: accents, sombre: false)
    }
    var dockHidden: Bool { menuBar && hideDock }

    func shortcut(_ a: Action) -> Shortcut? {
        cleared.contains(a.rawValue) ? nil : (shortcuts[a.rawValue] ?? a.defaultShortcut)
    }
    func ks(_ a: Action) -> KeyboardShortcut? { shortcut(a)?.swiftUI }
    func set(_ a: Action, _ s: Shortcut?) {
        cleared.removeAll { $0 == a.rawValue }
        if let s { shortcuts[a.rawValue] = s } else { cleared.append(a.rawValue) }
    }
    func reset(_ a: Action) {
        cleared.removeAll { $0 == a.rawValue }
        shortcuts[a.rawValue] = nil
    }
    func resetAll() { cleared = []; shortcuts = [:] }
    func isDefault(_ a: Action) -> Bool { shortcut(a) == a.defaultShortcut }

    func autoQuitHours(for key: String) -> Int { autoQuitRules[key] ?? autoQuitHours }
    func setRule(_ key: String, _ hours: Int?) { autoQuitRules[key] = hours }
}
