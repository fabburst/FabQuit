import SwiftUI

/// Le sélecteur de macOS, sur une couleur gardée en nombre.
struct Pinceau: View {
    let titre: String
    @Binding var valeur: Int

    var body: some View {
        ColorPicker(titre, selection: Binding(get: { Color(hex: valeur) }, set: { valeur = $0.hex }), supportsOpacity: false)
    }
}

/// Créer ou modifier un thème : à la main, ou à partir de couleurs aimées.
struct EditeurTheme: View {
    let fermer: () -> Void
    @State var theme: ThemePerso
    @State var accent: Int
    let existe: Bool
    let enregistrer: (ThemePerso, Int) -> Void
    let supprimer: () -> Void

    @State private var miennes = [0xC2577A]
    @State private var propositions: [ThemePerso.Proposition] = []
    @State private var ajuster = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(L.t("backThemes"), systemImage: "chevron.left", action: fermer)
                    .buttonStyle(.borderless)
                Spacer()
                Text(L.t(existe ? "editTheme" : "newTheme")).taille(13, .semibold)
            }
            .padding(.horizontal, 20).padding(.top, 6)
            HStack(alignment: .top, spacing: 0) {
                formulaire.frame(width: 360)
                VStack(spacing: 12) {
                    Apercu(titre: L.t("mode.clair"), face: theme.lisible().clair, accent: accent, sombre: false)
                    Apercu(titre: L.t("mode.sombre"), face: theme.lisible().sombre, accent: accent, sombre: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 20).padding(.trailing, 20)
            }
            HStack {
                if existe { Button(L.t("deleteTheme"), role: .destructive) { supprimer(); fermer() } }
                Spacer()
                Button(L.t("cancel"), role: .cancel) { fermer() }.keyboardShortcut(.cancelAction)
                Button(L.t("save")) {
                    var t = theme.lisible()
                    if t.nom.trimmingCharacters(in: .whitespaces).isEmpty { t.nom = L.t("myTheme") }
                    enregistrer(t, accent)
                    fermer()
                }
                .keyboardShortcut(.defaultAction)
            }
            .padding(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var formulaire: some View {
        Form {
            Section {
                HStack {
                    ForEach(miennes.indices, id: \.self) { i in Pinceau(titre: "\(L.t("color")) \(i + 1)", valeur: $miennes[i]).labelsHidden() }
                    Button(L.t("addColor"), systemImage: "plus") { miennes.append(miennes.count == 1 ? 0x2F7F8F : 0xE8C46A) }.disabled(miennes.count == 3)
                        .labelStyle(.iconOnly)
                    Button(L.t("removeColor"), systemImage: "minus") { miennes.removeLast() }.disabled(miennes.count == 1)
                        .labelStyle(.iconOnly)
                    Spacer()
                    Button(L.t("generate")) { propositions = ThemePerso.propositions(miennes) }
                }
            } header: { Titre(L.t("myColors")) }
            ForEach(propositions, id: \.theme.id) { p in
                Section {
                    Button {
                        // Le thème en cours garde son identité : on ne crée pas un doublon en le modifiant.
                        var t = p.theme
                        t.id = theme.id
                        (theme, accent) = (t, p.accent)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(p.theme.nom).taille(12, .semibold)
                            HStack(spacing: 4) {
                                ForEach(Array([p.theme.clair.fond, p.theme.clair.surface, p.accent, p.theme.sombre.fond].enumerated()), id: \.offset) { _, c in
                                    RoundedRectangle(cornerRadius: 5).fill(Color(hex: c)).frame(height: 20).overlay { RoundedRectangle(cornerRadius: 5).strokeBorder(.quaternary) }
                                }
                            }
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
            Section { TextField(L.t("name"), text: $theme.nom) }
            Section {
                Pinceau(titre: L.t("background.color"), valeur: Binding(get: { theme.clair.fond }, set: { fond in
                    var t = ThemePerso.deriver(nom: theme.nom, fond: fond)
                    t.id = theme.id
                    theme = t
                }))
            }
            Section { Pinceau(titre: L.t("accentShort"), valeur: $accent) }
            Section {
                Toggle(L.t("adjust"), isOn: $ajuster)
            } footer: {
                if theme.lisible() != theme { Explication(L.t("reinforced")) }
            }
            if ajuster {
                couleurs($theme.clair, L.t("mode.clair"))
                couleurs($theme.sombre, L.t("mode.sombre"))
            }
        }
        .formStyle(.grouped)
    }

    @ViewBuilder private func couleurs(_ f: Binding<Face>, _ titre: String) -> some View {
        Section { Pinceau(titre: L.t("background.color"), valeur: f.fond) } header: { Titre(titre) }
        Section { Pinceau(titre: L.t("cards"), valeur: f.surface) }
        Section { Pinceau(titre: L.t("textColor"), valeur: f.texte) }
        Section { Pinceau(titre: L.t("textSecondary"), valeur: f.secondaire) }
    }
}

/// La liste des apps en miniature, avec les couleurs en cours de réglage.
private struct Apercu: View {
    let titre: String, face: Face, accent: Int, sombre: Bool

    var body: some View {
        let lisible = Contraste.lisible(accent, sur: face, sombre: sombre)
        VStack(alignment: .leading, spacing: 8) {
            Text(titre).taille(11, .semibold)
            VStack(alignment: .leading, spacing: 6) {
                ForEach(["Safari", "Mail"], id: \.self) { nom in
                    HStack(spacing: 8) {
                        Image(systemName: nom == "Safari" ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(nom == "Safari" ? Color(hex: lisible) : Color(hex: face.secondaire))
                        Text(nom).taille(12, .medium)
                        Spacer()
                        Text("210 Mo").taille(10).foregroundStyle(Color(hex: face.secondaire))
                    }
                }
                Text(L.f("quitN", 1)).taille(12, .semibold)
                    .foregroundStyle(Color(hex: Contraste.texte(sur: lisible)))
                    .padding(.horizontal, 14).padding(.vertical, 5)
                    .background(Color(hex: lisible), in: .capsule)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(10).background(Color(hex: face.surface), in: .rect(cornerRadius: 12))
        }
        .foregroundStyle(Color(hex: face.texte))
        .padding(12).background(Color(hex: face.fond), in: .rect(cornerRadius: 16))
        .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(.quaternary) }
        .environment(\.colorScheme, sombre ? .dark : .light)
    }
}
