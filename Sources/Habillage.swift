import AppKit
import SwiftUI

extension Color {
    init(hex: Int) { self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255) }

    var hex: Int {
        guard let c = NSColor(self).usingColorSpace(.sRGB) else { return 0 }
        func o(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return o(c.redComponent) << 16 | o(c.greenComponent) << 8 | o(c.blueComponent)
    }
}

/// Police choisie pour toute l'appli (Réglages › Apparence › Texte).
enum PoliceTexte: String, CaseIterable, Identifiable {
    case systeme, arrondie, serif, mono
    var id: Self { self }
    var dessin: Font.Design { switch self { case .systeme: .default; case .arrondie: .rounded; case .serif: .serif; case .mono: .monospaced } }
}

extension EnvironmentValues {
    /// Le thème en cours ; nil pour les couleurs du système.
    @Entry var face: Face? = nil
    /// L'accent choisi et la couleur lisible à poser dessus.
    @Entry var accent = Color.accentColor
    @Entry var surAccent = Color.white
    @Entry var echelle: CGFloat = 1
}

/// Texte et icônes secondaires : la couleur du thème, ou un gris système assez soutenu pour être lu.
struct Discret: ShapeStyle {
    func resolve(in environment: EnvironmentValues) -> some ShapeStyle {
        environment.face.map { AnyShapeStyle(Color(hex: $0.secondaire)) } ?? AnyShapeStyle(Color.primary.opacity(0.62))
    }
}

extension ShapeStyle where Self == Discret {
    static var discret: Discret { Discret() }
}

/// macOS n'a pas de taille de texte dynamique : chaque taille est mise à l'échelle ici.
private struct Taille: ViewModifier {
    @Environment(\.echelle) private var echelle
    let taille: CGFloat, graisse: Font.Weight

    func body(content: Content) -> some View { content.font(.system(size: taille * echelle, weight: graisse)) }
}

/// Couleurs de texte du thème.
private struct Encre: ViewModifier {
    let face: Face?

    func body(content: Content) -> some View {
        if let face { content.foregroundStyle(Color(hex: face.texte), Color(hex: face.secondaire)) } else { content }
    }
}

/// Applique thème, accent, police et taille à une fenêtre. Le mode clair ou sombre est posé sur `NSApp`.
private struct Habillage: ViewModifier {
    @ObservedObject var p = Prefs.shared
    @Environment(\.colorScheme) private var schema
    let reglages: Bool

    func body(content: Content) -> some View {
        let sombre = schema == .dark
        let face = Selection.face(p.palette, perso: p.themes, sombre: sombre)
        var couleur = Selection.accent(p.accent, perso: p.accents, sombre: sombre)
        if let face { couleur = Contraste.lisible(couleur, sur: face, sombre: sombre) }
        return content
            .modifier(Encre(face: reglages ? nil : face))
            .tint(Color(hex: couleur))
            .fontDesign(p.police.dessin)
            .font(.system(size: NSFont.systemFontSize * p.taille))
            .environment(\.face, face)
            .environment(\.accent, Color(hex: couleur))
            .environment(\.surAccent, Color(hex: Contraste.texte(sur: couleur)))
            .environment(\.echelle, p.taille)
    }
}

private struct Fond: ViewModifier {
    @Environment(\.face) private var face
    let barre: Bool

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(face == nil ? .automatic : .hidden)
            .background { if let face { Color(hex: barre ? face.surface : face.fond).ignoresSafeArea() } }
    }
}

extension View {
    /// `reglages` garde l'encre du système : teintée par le thème, elle noircit les séparateurs des formulaires.
    func habillage(reglages: Bool = false) -> some View { modifier(Habillage(reglages: reglages)) }
    /// Fond du thème ; `barre` pour la barre latérale.
    func fond(barre: Bool = false) -> some View { modifier(Fond(barre: barre)) }
    func taille(_ t: CGFloat, _ graisse: Font.Weight = .regular) -> some View { modifier(Taille(taille: t, graisse: graisse)) }
}
