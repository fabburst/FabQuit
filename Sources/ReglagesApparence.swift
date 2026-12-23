import SwiftUI

/// Titre d'un groupe, en graisse normale.
struct Titre: View {
    let texte: String
    init(_ texte: String) { self.texte = texte }
    var body: some View { Text(texte).taille(13).frame(maxWidth: .infinity, alignment: .leading) }
}

/// Explication sous la dernière carte d'un groupe, alignée à gauche.
struct Explication: View {
    let texte: String
    init(_ texte: String) { self.texte = texte }
    var body: some View { Text(texte).taille(11).foregroundStyle(.secondary).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading) }
}

struct PageApparence: View {
    @ObservedObject var p = Prefs.shared
    @Environment(\.colorScheme) private var schema
    @State var edition: ThemePerso?
    @State var nouvelAccent = false
    @State private var nomAccent = ""
    @State private var couleurAccent = 0xC2577A

    var body: some View {
        // L'éditeur prend la place de la page : pas de fenêtre par-dessus.
        if let t = edition {
            EditeurTheme(fermer: { edition = nil }, theme: t, accent: Selection.accent(p.accent, perso: p.accents, sombre: false),
                         existe: p.themes.contains { $0.id == t.id }, enregistrer: enregistrer, supprimer: { supprimer(t.id) })
                .id(t.id)
        } else {
            liste
        }
    }

    private var liste: some View {
        let sombre = schema == .dark
        return Form {
            Section {
                Picker(L.t("mode"), selection: $p.mode) {
                    ForEach(["automatique", "clair", "sombre"], id: \.self) { Text(L.t("mode.\($0)")).tag($0) }
                }
                .pickerStyle(.segmented)
            } header: { Titre(L.t("lightDark")) } footer: { Explication(L.t("modeHelp")) }
            Section {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 72, maximum: 92), spacing: 8)], alignment: .leading, spacing: 10) {
                    ForEach(Palette.allCases) { t in
                        tuile(L.t("theme.\(t.rawValue)"), p.palette == t.rawValue, t.face(sombre: false), t.face(sombre: true)) { p.palette = t.rawValue }
                    }
                    ForEach(p.themes) { t in
                        tuile(t.nom, p.palette == t.id, t.clair, t.sombre) { p.palette = t.id }
                            .contextMenu {
                                Button(L.t("edit…")) { edition = t }
                                Button(L.t("delete"), role: .destructive) { supprimer(t.id) }
                            }
                    }
                    choix(L.t("create"), selectionne: false) { edition = ThemePerso.deriver(nom: "", fond: 0xD9CBE8) } pastille: {
                        Image(systemName: "plus").frame(width: 56, height: 38)
                    }
                }
            } header: { Titre(L.t("themeTitle")) } footer: {
                if let t = p.themes.first(where: { $0.id == p.palette }) {
                    Button(L.f("editNamed", t.nom)) { edition = t }.frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Explication(L.t("themeHelp"))
                }
            }
            Section {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 26, maximum: 26), spacing: 14)], alignment: .leading, spacing: 10) {
                    ForEach(Accent.allCases) { a in pastille(L.t("accent.\(a.rawValue)"), a.rawValue, a.couleur(sombre: sombre)) }
                    ForEach(p.accents) { a in
                        pastille(a.nom, a.id, a.couleur).contextMenu { Button(L.t("delete"), role: .destructive) { supprimerAccent(a.id) } }
                    }
                    Button(L.t("createAccent"), systemImage: "plus") { nouvelAccent.toggle() }
                        .labelStyle(.iconOnly).buttonStyle(.plain).frame(width: 26, height: 26).help(L.t("createAccent"))
                }
                .padding(.vertical, 4)
            } header: { Titre(L.t("accentTitle")) }
            if nouvelAccent {
                Section { TextField(L.t("accentName"), text: $nomAccent) } header: { Titre(L.t("newAccent")) }
                Section { Pinceau(titre: L.t("color"), valeur: $couleurAccent) }
                Section {
                    Button(L.t("saveAccent")) {
                        let nom = nomAccent.trimmingCharacters(in: .whitespaces)
                        ajouterAccent(AccentPerso(nom: nom.isEmpty ? NomCouleur.proche(couleurAccent) : nom, couleur: couleurAccent))
                        (nomAccent, nouvelAccent) = ("", false)
                    }
                }
            }
            Section {
                Picker(L.t("font"), selection: $p.police) {
                    ForEach(PoliceTexte.allCases) { Text(L.t("font.\($0.rawValue)")).tag($0) }
                }
                .pickerStyle(.segmented)
            } header: { Titre(L.t("textTitle")) }
            Section {
                LabeledContent(L.t("textSize")) {
                    HStack {
                        Slider(value: $p.taille, in: 0.8...1.8, step: 0.05).labelsHidden().accessibilityLabel(L.t("textSize"))
                        Text(p.taille, format: .percent.precision(.fractionLength(0))).monospacedDigit().frame(minWidth: 46, alignment: .trailing)
                        Button(L.t("reset")) { p.taille = 1 }.disabled(p.taille == 1)
                    }
                }
            } footer: { Explication(L.t("textHelp")) }
            Section {
                Toggle(L.t("tintIcon"), isOn: $p.tintIcon)
            } header: { Titre(L.t("iconTitle")) }
        }
        .formStyle(.grouped)
    }

    private func enregistrer(_ t: ThemePerso, couleur: Int) {
        if let i = p.themes.firstIndex(where: { $0.id == t.id }) { p.themes[i] = t } else { p.themes.append(t) }
        p.palette = t.id
        // L'accent de l'éditeur : un accent déjà là, sinon un nouveau.
        guard couleur != Selection.accent(p.accent, perso: p.accents, sombre: false) else { return }
        if let a = Accent.allCases.first(where: { $0.couleur(sombre: false) == couleur }) { p.accent = a.rawValue }
        else if let a = p.accents.first(where: { $0.couleur == couleur }) { p.accent = a.id }
        else { ajouterAccent(AccentPerso(nom: NomCouleur.proche(couleur), couleur: couleur)) }
    }

    private func ajouterAccent(_ a: AccentPerso) {
        p.accents.append(a)
        p.accent = a.id
    }

    private func supprimer(_ id: String) {
        p.themes.removeAll { $0.id == id }
        if p.palette == id { p.palette = Palette.classique.rawValue }
    }

    private func supprimerAccent(_ id: String) {
        p.accents.removeAll { $0.id == id }
        if p.accent == id { p.accent = Accent.bleu.rawValue }
    }

    /// Les deux faces du thème : claire à gauche, sombre à droite.
    private func tuile(_ nom: String, _ selectionne: Bool, _ clair: Face?, _ sombre: Face?, action: @escaping () -> Void) -> some View {
        choix(nom, selectionne: selectionne, action: action) {
            HStack(spacing: 0) {
                moitie(clair, fond: 0xFFFFFF, surface: 0xE9E9EB)
                moitie(sombre, fond: 0x1E1E1E, surface: 0x333336)
            }
            .frame(width: 56, height: 38)
            .clipShape(.rect(cornerRadius: 7))
        }
        .help(L.f("twoFaces", nom))
    }

    private func pastille(_ nom: String, _ id: String, _ couleur: Int) -> some View {
        Button { p.accent = id } label: {
            Circle().fill(Color(hex: couleur)).frame(width: 26, height: 26)
                .overlay { if id == p.accent { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Color(hex: Contraste.texte(sur: couleur))) } }
        }
        .accessibilityAddTraits(id == p.accent ? .isSelected : [])
        .buttonStyle(.plain).help(nom).accessibilityLabel(nom)
    }

    /// `fond` et `surface` : les couleurs du système quand le thème les reprend.
    private func moitie(_ face: Face?, fond: Int, surface: Int) -> some View {
        Color(hex: face?.fond ?? fond)
            .overlay(alignment: .bottom) { Color(hex: face?.surface ?? surface).frame(height: 14) }
    }

    private func choix(_ nom: String, selectionne: Bool, action: @escaping () -> Void, @ViewBuilder pastille: () -> some View) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                pastille().overlay { RoundedRectangle(cornerRadius: 7).strokeBorder(selectionne ? AnyShapeStyle(.tint) : AnyShapeStyle(.quaternary), lineWidth: selectionne ? 2.5 : 1) }
                Text(nom).taille(10).lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectionne ? .isSelected : [])
    }
}
