import AppKit
import SwiftUI

enum Action: String, CaseIterable, Identifiable {
    case open, quit, force, checkAll, uncheckAll, refresh, search
    var id: String { rawValue }

    var defaultShortcut: Shortcut {
        switch self {
        case .open: return Shortcut(keyCode: 12, chars: "q", mods: [.control, .option])
        case .quit: return Shortcut(keyCode: 36, chars: "\r", mods: [])
        case .force: return Shortcut(keyCode: 36, chars: "\r", mods: [.command, .shift])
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

let accentColors: [(name: String, color: Color)] = [
    ("red", .red), ("orange", .orange), ("yellow", .yellow), ("green", .green), ("teal", .teal),
    ("blue", .blue), ("indigo", .indigo), ("purple", .purple), ("pink", .pink), ("graphite", .gray),
]

final class Prefs: ObservableObject {
    static let shared = Prefs()
    private let d = UserDefaults.standard

    @Published var language: String { didSet { d.set(language, forKey: "language") } }      // system | fr | en
    @Published var appearance: String { didSet { d.set(appearance, forKey: "appearance") } } // system | light | dark
    @Published var accent: String { didSet { d.set(accent, forKey: "accent") } }
    @Published var menuBar: Bool { didSet { d.set(menuBar, forKey: "menuBar") } }
    @Published var hideDock: Bool { didSet { d.set(hideDock, forKey: "hideDock") } }
    @Published private(set) var shortcuts: [String: Shortcut] {
        didSet { d.set(try? JSONEncoder().encode(shortcuts), forKey: "shortcuts") }
    }

    private init() {
        language = d.string(forKey: "language") ?? "system"
        appearance = d.string(forKey: "appearance") ?? "system"
        accent = d.string(forKey: "accent") ?? "red"
        menuBar = d.bool(forKey: "menuBar")
        hideDock = d.bool(forKey: "hideDock")
        shortcuts = (d.data(forKey: "shortcuts")).flatMap { try? JSONDecoder().decode([String: Shortcut].self, from: $0) } ?? [:]
    }

    var accentColor: Color { accentColors.first { $0.name == accent }?.color ?? .red }
    var dockHidden: Bool { menuBar && hideDock }

    func shortcut(_ a: Action) -> Shortcut { shortcuts[a.rawValue] ?? a.defaultShortcut }
    func ks(_ a: Action) -> KeyboardShortcut? { shortcut(a).swiftUI }
    func set(_ a: Action, _ s: Shortcut) { shortcuts[a.rawValue] = s }
    func reset(_ a: Action) { shortcuts[a.rawValue] = nil }
    func resetAll() { shortcuts = [:] }
}
