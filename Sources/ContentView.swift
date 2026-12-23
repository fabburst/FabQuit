import SwiftUI
import AppKit

struct AppIcon: View {
    let item: AppItem
    var body: some View {
        Group {
            if let icon = item.app.icon { Image(nsImage: icon).resizable() }
            else { Image(systemName: "app.dashed").resizable().foregroundStyle(.discret) }
        }
        .frame(width: 28, height: 28)
    }
}

struct Row: View {
    let item: AppItem
    let quitting: Bool
    @ObservedObject var m: Model
    @ObservedObject var p = Prefs.shared
    @Environment(\.accent) private var accent
    var hover: Bool { m.hovered == item.key }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: quitting ? "checkmark.circle.fill" : "circle")
                .taille(17)
                .foregroundStyle(quitting ? AnyShapeStyle(accent) : AnyShapeStyle(.discret))
            AppIcon(item: item).opacity(quitting ? 1 : 0.45)
            VStack(alignment: .leading, spacing: 1) {
                Text(item.name).taille(13, .medium)
                    .foregroundStyle(quitting ? AnyShapeStyle(.primary) : AnyShapeStyle(.discret))
                subtitle
            }
            Spacer()
            if let bytes = m.memory[item.id] {
                Text(Memory.format(bytes)).taille(11).monospacedDigit().foregroundStyle(.discret)
            }
            Button { m.setExcluded(item, true) } label: {
                Image(systemName: "pin.fill").taille(11)
            }
            .buttonStyle(.borderless)
            .help(L.t("alwaysExclude"))
            .opacity(hover ? 1 : 0)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(RoundedRectangle(cornerRadius: 8).fill(hover ? Color.primary.opacity(0.06) : .clear))
        .contentShape(Rectangle())
        .onTapGesture { m.toggle(item) }
        .onHover { h in if h { m.hovered = item.key } else if m.hovered == item.key { m.hovered = nil } }
        .contextMenu {
            Button(L.t("alwaysExclude")) { m.setExcluded(item, true) }
            if !item.isBackground {
                Menu(L.t("autoQuitMenu")) {
                    rule(nil, "\(L.t("default")) (\(L.f("hoursN", p.autoQuitHours)))")
                    rule(0, L.t("never"))
                    Divider()
                    ForEach(autoQuitChoices, id: \.self) { rule($0, L.f("hoursN", $0)) }
                }
            }
        }
    }

    @ViewBuilder var subtitle: some View {
        let rule = p.autoQuitRules[item.key]
        let parts = [item.isBackground ? L.t("background") : nil,
                     rule.map { $0 == 0 ? "\(L.t("autoQuitMenu")) : \(L.t("never"))" : "\(L.t("autoQuitMenu")) : \(L.f("hoursN", $0))" }]
            .compactMap { $0 }
        if !parts.isEmpty {
            Text(parts.joined(separator: " · ")).taille(10).foregroundStyle(.discret)
        }
    }

    func rule(_ hours: Int?, _ title: String) -> some View {
        Toggle(title, isOn: Binding(get: { p.autoQuitRules[item.key] == hours },
                                    set: { _ in p.setRule(item.key, hours) }))
    }
}

struct ExcludedRow: View {
    let item: AppItem
    @ObservedObject var m: Model
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "pin.fill").taille(11).foregroundStyle(.orange).frame(width: 17)
            AppIcon(item: item).opacity(0.6)
            Text(item.name).taille(13).foregroundStyle(.discret)
            Spacer()
            if let bytes = m.memory[item.id] {
                Text(Memory.format(bytes)).taille(11).monospacedDigit().foregroundStyle(.discret)
            }
            Button(L.t("remove")) { m.setExcluded(item, false) }.buttonStyle(.borderless).taille(11)
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
    }
}

struct VisualEffect: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView(); v.material = .sidebar; v.blendingMode = .behindWindow; v.state = .active; return v
    }
    func updateNSView(_ v: NSVisualEffectView, context: Context) {}
}

struct ContentView: View {
    @ObservedObject var m: Model
    var openSettings: () -> Void = {}

    var body: some View { MainList(m: m, openSettings: openSettings).habillage() }
}

private struct Arriere: View {
    @Environment(\.face) private var face
    var body: some View {
        if let face { Color(hex: face.fond) } else { VisualEffect() }
    }
}

struct MainList: View {
    @ObservedObject var m: Model
    @ObservedObject var p = Prefs.shared
    @Environment(\.surAccent) private var surAccent
    @Environment(\.controlActiveState) private var etat
    @FocusState private var searchFocused: Bool
    var openSettings: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    ForEach(m.visible) { item in
                        Row(item: item, quitting: !m.keep.contains(item.key), m: m)
                    }
                    if !m.excludedItems.isEmpty {
                        Text(L.t("alwaysExcluded")).taille(10, .semibold).foregroundStyle(.discret)
                            .padding(.horizontal, 10).padding(.top, 14).padding(.bottom, 2)
                        ForEach(m.excludedItems) { ExcludedRow(item: $0, m: m) }
                    }
                }
                .padding(.horizontal, 8).padding(.bottom, 8)
            }
            if !m.stillOpen.isEmpty { stillOpenBanner }
            Divider()
            footer
        }
        .frame(minWidth: 400, idealWidth: 420, minHeight: 480, idealHeight: 580)
        .background(Arriere().ignoresSafeArea())
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("FabQuit").taille(20, .bold)
                Text(countLabel).taille(12).foregroundStyle(.discret)
                Spacer()
            }
            HStack(spacing: 10) {
                profileMenu
                Spacer()
                Button { p.sortByMemory.toggle(); m.refresh() } label: {
                    Image(systemName: p.sortByMemory ? "memorychip.fill" : "textformat")
                }
                .help(p.sortByMemory ? L.t("sortName") : L.t("sortMemory"))
                Button { m.checkAll() } label: { Image(systemName: "checkmark.circle") }
                    .keyboardShortcut(p.ks(.checkAll))
                    .help(helpText(.checkAll))
                Button { m.uncheckAll() } label: { Image(systemName: "circle") }
                    .keyboardShortcut(p.ks(.uncheckAll))
                    .help(helpText(.uncheckAll))
                Button { m.refresh() } label: { Image(systemName: "arrow.clockwise") }
                    .keyboardShortcut(p.ks(.refresh))
                    .help(helpText(.refresh))
            }
            .buttonStyle(.borderless)
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.discret)
                TextField(p.shortcut(.search).map { "\(L.t("search")) (\($0.display))" } ?? L.t("search"), text: $m.search)
                    .textFieldStyle(.plain).focused($searchFocused)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(7)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color.primary.opacity(0.07)))
            Button("") { searchFocused = true }.keyboardShortcut(p.ks(.search)).hidden().frame(height: 0)
        }
        .padding(.horizontal, 16).padding(.top, 28).padding(.bottom, 8)
    }

    var countLabel: String {
        let count = L.f("toQuitCount", m.toQuit.count, m.items.count)
        let bytes = m.totalToQuitMemory
        return bytes > 0 ? "\(count) · \(L.f("freed", Memory.format(bytes)))" : count
    }

    var profileMenu: some View {
        let active = p.profiles.first { $0.id == p.activeProfile }
        return Menu {
            Toggle(L.t("noProfile"), isOn: Binding(get: { active == nil }, set: { _ in m.apply(nil) }))
            ForEach(p.profiles) { profile in
                Toggle(profile.name, isOn: Binding(get: { active?.id == profile.id }, set: { _ in m.apply(profile) }))
            }
            Divider()
            Button(L.t("saveProfile")) { m.saveProfile() }
            Button(L.t("manageProfiles"), action: openSettings)
        } label: {
            Label(active?.name ?? L.t("profile"), systemImage: "person.2")
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
    }

    var stillOpenBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
            Text(L.f("stillOpen", m.stillOpen.map(\.name).joined(separator: ", ")))
                .taille(11).lineLimit(2)
            Spacer()
            Button(L.t("show")) { m.showStillOpen() }
            Button(L.t("force")) { m.forceStillOpen() }
        }
        .controlSize(.small)
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Color.orange.opacity(0.12))
    }

    var footer: some View {
        HStack(spacing: 8) {
            if !m.lastSession.isEmpty {
                Button { m.reopenLastSession() } label: {
                    Label(L.f("reopenN", m.lastSession.count), systemImage: "arrow.uturn.backward")
                }
                .keyboardShortcut(p.ks(.reopen))
                .help(helpText(.reopen))
            } else {
                Text(m.status.isEmpty ? (p.shortcut(.open).map { L.f("hint", $0.display) } ?? "") : m.status)
                    .taille(11).foregroundStyle(.discret).lineLimit(1)
            }
            Spacer()
            Button(L.t("force")) { m.quit(force: true) }
                .keyboardShortcut(p.ks(.force))
                .disabled(m.toQuit.isEmpty)
            Button { m.quit(force: false) } label: {
                Label(L.f("quitN", m.toQuit.count), systemImage: "power").frame(minWidth: 90)
                    .foregroundStyle(m.toQuit.isEmpty || etat == .inactive ? AnyShapeStyle(.primary) : AnyShapeStyle(surAccent))
            }
            .keyboardShortcut(p.ks(.quit))
            .buttonStyle(.borderedProminent)
            .disabled(m.toQuit.isEmpty)
        }
        .controlSize(.large)
        // Les boutons gardent les couleurs de macOS : sinon leur fond prend la couleur du texte du thème.
        .foregroundStyle(Color.primary, Color.secondary)
        .padding(12)
    }

    func helpText(_ a: Action) -> String {
        p.shortcut(a).map { "\(L.t("action.\(a.rawValue)")) (\($0.display))" } ?? L.t("action.\(a.rawValue)")
    }
}
