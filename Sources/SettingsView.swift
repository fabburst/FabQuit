import SwiftUI
import AppKit

final class RecorderState: ObservableObject {
    @Published var recording = false
    private var monitor: Any?

    func start(requireModifier: Bool, onCapture: @escaping (Shortcut) -> Void) {
        HotKey.shared.unregister() // otherwise the current global shortcut fires instead of being recorded
        recording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
            guard let self else { return e }
            let s = Shortcut(keyCode: e.keyCode, chars: e.charactersIgnoringModifiers?.lowercased() ?? "", mods: e.modifierFlags)
            if e.keyCode == 53 && s.mods == 0 { self.stop(); return nil }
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
        HotKey.shared.register(Prefs.shared.shortcut(.open))
    }
}

struct RecorderButton: View {
    let action: Action
    @ObservedObject var p = Prefs.shared
    @StateObject private var r = RecorderState()

    var body: some View {
        HStack(spacing: 6) {
            Button {
                if r.recording { r.stop() } else { r.start(requireModifier: action == .open) { p.set(action, $0) } }
            } label: {
                Text(r.recording ? L.t("typeShortcut") : p.shortcut(action).display)
                    .frame(minWidth: 110)
                    .foregroundStyle(r.recording ? p.accentColor : .primary)
            }
            Button { p.reset(action) } label: { Image(systemName: "arrow.uturn.backward") }
                .buttonStyle(.borderless)
                .help(L.t("reset"))
                .disabled(p.shortcut(action) == action.defaultShortcut)
        }
    }
}

struct SettingsView: View {
    @ObservedObject var p = Prefs.shared

    var body: some View {
        TabView {
            general.tabItem { Label(L.t("general"), systemImage: "gearshape") }
            shortcuts.tabItem { Label(L.t("shortcuts"), systemImage: "keyboard") }
        }
        .padding(12)
        .frame(width: 480, height: 420)
        .tint(p.accentColor)
    }

    var general: some View {
        Form {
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
            Toggle(L.t("menuBar"), isOn: $p.menuBar)
            Toggle(L.t("hideDock"), isOn: $p.hideDock)
                .disabled(!p.menuBar)
                .help(L.t("hideDockHelp"))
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
}
