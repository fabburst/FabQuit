import SwiftUI
import AppKit

struct AppIcon: View {
    let item: AppItem
    var body: some View {
        Group {
            if let icon = item.app.icon { Image(nsImage: icon).resizable() }
            else { Image(systemName: "app.dashed").resizable().foregroundStyle(.secondary) }
        }
        .frame(width: 28, height: 28)
    }
}

struct Row: View {
    let item: AppItem
    let quitting: Bool
    @ObservedObject var m: Model
    @ObservedObject var p = Prefs.shared
    var hover: Bool { m.hovered == item.key }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: quitting ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 17))
                .foregroundStyle(quitting ? p.accentColor : Color.secondary)
            AppIcon(item: item).opacity(quitting ? 1 : 0.45)
            VStack(alignment: .leading, spacing: 1) {
                Text(item.name).font(.system(size: 13, weight: .medium))
                    .foregroundStyle(quitting ? .primary : .secondary)
                if item.isBackground {
                    Text(L.t("background")).font(.system(size: 10)).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button { m.setExcluded(item, true) } label: {
                Image(systemName: "pin.fill").font(.system(size: 11))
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
    }
}

struct ExcludedRow: View {
    let item: AppItem
    let onRemove: () -> Void
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "pin.fill").font(.system(size: 11)).foregroundStyle(.orange).frame(width: 17)
            AppIcon(item: item).opacity(0.6)
            Text(item.name).font(.system(size: 13)).foregroundStyle(.secondary)
            Spacer()
            Button(L.t("remove"), action: onRemove).buttonStyle(.borderless).font(.system(size: 11))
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
    @ObservedObject var p = Prefs.shared
    @FocusState private var searchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    ForEach(m.visible) { item in
                        Row(item: item, quitting: !m.keep.contains(item.key), m: m)
                    }
                    if !m.excludedItems.isEmpty {
                        Text(L.t("alwaysExcluded")).font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary)
                            .padding(.horizontal, 10).padding(.top, 14).padding(.bottom, 2)
                        ForEach(m.excludedItems) { item in
                            ExcludedRow(item: item) { m.setExcluded(item, false) }
                        }
                    }
                }
                .padding(.horizontal, 8).padding(.bottom, 8)
            }
            Divider()
            footer
        }
        .frame(minWidth: 380, idealWidth: 400, minHeight: 460, idealHeight: 560)
        .background(VisualEffect().ignoresSafeArea())
        .tint(p.accentColor)
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("QuitAll").font(.system(size: 20, weight: .bold))
                Text(L.f("toQuitCount", m.toQuit.count, m.items.count))
                    .font(.system(size: 12)).foregroundStyle(.secondary)
                Spacer()
                Button { m.checkAll() } label: { Image(systemName: "checkmark.circle") }
                    .keyboardShortcut(p.ks(.checkAll))
                    .help("\(L.t("action.checkAll")) (\(p.shortcut(.checkAll).display))")
                Button { m.uncheckAll() } label: { Image(systemName: "circle") }
                    .keyboardShortcut(p.ks(.uncheckAll))
                    .help("\(L.t("action.uncheckAll")) (\(p.shortcut(.uncheckAll).display))")
                Button { m.refresh() } label: { Image(systemName: "arrow.clockwise") }
                    .keyboardShortcut(p.ks(.refresh))
                    .help("\(L.t("action.refresh")) (\(p.shortcut(.refresh).display))")
            }
            .buttonStyle(.borderless)
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("\(L.t("search")) (\(p.shortcut(.search).display))", text: $m.search)
                    .textFieldStyle(.plain).focused($searchFocused)
            }
            .padding(7)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color.primary.opacity(0.07)))
            Button("") { searchFocused = true }.keyboardShortcut(p.ks(.search)).hidden().frame(height: 0)
        }
        .padding(.horizontal, 16).padding(.top, 28).padding(.bottom, 8)
    }

    var footer: some View {
        HStack(spacing: 8) {
            Text(m.status.isEmpty ? L.f("hint", p.shortcut(.open).display) : m.status)
                .font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1)
            Spacer()
            Button(L.t("force")) { m.quit(force: true) }
                .keyboardShortcut(p.ks(.force))
                .disabled(m.toQuit.isEmpty)
            Button { m.quit(force: false) } label: {
                Label(L.f("quitN", m.toQuit.count), systemImage: "power").frame(minWidth: 90)
            }
            .keyboardShortcut(p.ks(.quit))
            .buttonStyle(.borderedProminent)
            .disabled(m.toQuit.isEmpty)
        }
        .controlSize(.large)
        .padding(12)
    }
}
