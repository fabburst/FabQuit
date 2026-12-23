import Foundation

/// Un thème créé par l'utilisateur, à côté des palettes fournies.
struct ThemePerso: Codable, Equatable, Identifiable, Sendable {
    var id: String, nom: String
    var clair: Face, sombre: Face

    struct Proposition: Sendable { var theme: ThemePerso; let accent: Int }

    static func lire(_ d: Data) -> [ThemePerso] { (try? JSONDecoder().decode([ThemePerso].self, from: d)) ?? [] }

    /// Toutes les couleurs à partir d'un fond ; il est gardé dans le mode qui lui ressemble.
    static func deriver(nom: String, fond: Int) -> ThemePerso {
        let (h, s, _) = HSL.de(fond)
        let sa = min(s, 0.4), clair = Contraste.luminance(fond) > 0.3
        func c(_ sat: Double, _ lum: Double) -> Int { HSL.couleur(h, sat, lum) }
        // Un ton moyen ne porterait pas un texte clair : la face sombre est assombrie.
        var nuit = fond
        while !clair && Contraste.luminance(nuit) > 0.09 { nuit = Contraste.melange(nuit, 0x000000, 0.1) }
        return ThemePerso(id: "perso:" + UUID().uuidString, nom: nom,
            clair: Face(fond: clair ? fond : c(sa, 0.87), surface: c(sa, 0.95), texte: c(sa, 0.12), secondaire: c(sa, 0.35)),
            sombre: Face(fond: clair ? c(sa * 0.7, 0.15) : nuit, surface: c(sa * 0.7, clair ? 0.21 : HSL.de(nuit).2 + 0.06), texte: c(sa, 0.95), secondaire: c(sa * 0.5, 0.72)))
            .lisible()
    }

    /// Renforce les textes qui ne se liraient pas (4,5:1 sur le fond et les cartes).
    func lisible() -> ThemePerso {
        func corriger(_ f: inout Face, _ sombre: Bool) {
            for chemin in [\Face.texte, \Face.secondaire] {
                for _ in 0..<30 where min(Contraste.rapport(f[keyPath: chemin], f.fond), Contraste.rapport(f[keyPath: chemin], f.surface)) < 4.5 {
                    f[keyPath: chemin] = Contraste.melange(f[keyPath: chemin], sombre ? 0xFFFFFF : 0x000000, 0.12)
                }
            }
        }
        var t = self
        corriger(&t.clair, false)
        corriger(&t.sombre, true)
        return t
    }

    /// Trois thèmes tirés d'une, deux ou trois couleurs aimées.
    static func propositions(_ couleurs: [Int]) -> [Proposition] {
        let tri = couleurs.sorted { Contraste.luminance($0) > Contraste.luminance($1) }
        guard let a = tri.first else { return [] }
        func teinte(_ c: Int, _ l: Double, _ max: Double) -> Int { let (h, s, _) = HSL.de(c); return HSL.couleur(h, min(s, max), l) }
        func theme(_ genre: String, fond: Int, accent: Int, carte: Int? = nil, nuit: Int? = nil) -> Proposition {
            var t = deriver(nom: "\(genre) · \(NomCouleur.proche(accent))", fond: Contraste.luminance(fond) > 0.55 ? fond : teinte(fond, 0.89, 0.45))
            if let carte { t.clair.surface = teinte(carte, 0.95, 0.5); t.sombre.surface = teinte(carte, 0.22, 0.3) }
            if let nuit { t.sombre.fond = teinte(nuit, 0.13, 0.45); if carte == nil { t.sombre.surface = teinte(nuit, 0.20, 0.4) } }
            return Proposition(theme: t.lisible(), accent: accent)
        }
        switch tri.count {
        case 1:
            let (h, _, _) = HSL.de(a)
            return [theme("Fidèle", fond: a, accent: a), theme("Sobre", fond: teinte(a, 0.96, 0.12), accent: a),
                    theme("Contrasté", fond: HSL.couleur(h + 180, 0.35, 0.9), accent: a, nuit: a)]
        case 2:
            let b = tri[1]
            return [theme("Fidèle", fond: a, accent: b, nuit: b), theme("Inversé", fond: b, accent: a, carte: a, nuit: b),
                    theme("Doux", fond: teinte(a, 0.95, 0.2), accent: b, carte: a)]
        default:
            let b = tri[1], c = tri[2]
            return [theme("Fidèle", fond: a, accent: b, carte: c, nuit: c), theme("Deuxième accord", fond: b, accent: c, carte: a, nuit: c),
                    theme("Troisième accord", fond: c, accent: a, carte: b, nuit: b)]
        }
    }
}

struct AccentPerso: Codable, Equatable, Identifiable, Sendable {
    var id: String, nom: String, couleur: Int
    init(nom: String, couleur: Int) { (id, self.nom, self.couleur) = ("perso:" + UUID().uuidString, nom, couleur) }
    static func lire(_ d: Data) -> [AccentPerso] { (try? JSONDecoder().decode([AccentPerso].self, from: d)) ?? [] }
}

/// Retrouve un thème ou un accent, fourni ou créé, d'après la valeur enregistrée.
enum Selection {
    static func face(_ id: String, perso: [ThemePerso], sombre: Bool) -> Face? {
        if let t = perso.first(where: { $0.id == id }) { return sombre ? t.sombre : t.clair }
        return Palette(rawValue: id)?.face(sombre: sombre)
    }

    static func accent(_ id: String, perso: [AccentPerso], sombre: Bool) -> Int {
        perso.first { $0.id == id }?.couleur ?? (Accent(rawValue: id) ?? .bleu).couleur(sombre: sombre)
    }
}

enum NomCouleur {
    private static let noms: [(Int, String)] = [
        (0xC2303A, "Carmin"), (0xC2577A, "Framboise"), (0xE08A9A, "Rose"), (0x8A3F8F, "Prune"), (0xD9CBE8, "Lavande"), (0xB9A6DD, "Lilas"), (0x2F4B9A, "Outremer"),
        (0x4C8FD6, "Azur"), (0x1B2A4A, "Marine"), (0x2F7F8F, "Pétrole"), (0x7FC4C0, "Lagon"), (0x4F7A3A, "Fougère"), (0x9CAF88, "Sauge"),
        (0x8A8A2A, "Olive"), (0xE8C46A, "Miel"), (0xF0A040, "Abricot"), (0xD96A2A, "Mandarine"), (0xA0522D, "Terre cuite"), (0x6B4A32, "Café"),
        (0xE8DCC8, "Sable"), (0xF4F1EA, "Craie"), (0x8A8A90, "Ardoise"), (0x222228, "Encre"),
    ]

    static func proche(_ c: Int) -> String {
        func ecart(_ a: Int) -> Int { [16, 8, 0].reduce(0) { let d = (a >> $1 & 255) - (c >> $1 & 255); return $0 + d * d } }
        return noms.min { ecart($0.0) < ecart($1.0) }!.1
    }
}

enum HSL {
    static func de(_ c: Int) -> (Double, Double, Double) {
        let (r, v, b) = (Double(c >> 16 & 255) / 255, Double(c >> 8 & 255) / 255, Double(c & 255) / 255)
        let haut = max(r, v, b), bas = min(r, v, b), ecart = haut - bas, l = (haut + bas) / 2
        guard ecart > 0 else { return (0, 0, l) }
        var h = haut == r ? ((v - b) / ecart).truncatingRemainder(dividingBy: 6) : haut == v ? (b - r) / ecart + 2 : (r - v) / ecart + 4
        if h < 0 { h += 6 }
        return (h * 60, ecart / (1 - abs(2 * l - 1)), l)
    }

    static func couleur(_ h: Double, _ s: Double, _ l: Double) -> Int {
        tsl(h.truncatingRemainder(dividingBy: 360), s, l)
    }

    private static func tsl(_ h: Double, _ s: Double, _ l: Double) -> Int {
        let k = (1 - abs(2 * l - 1)) * s, x = k * (1 - abs((h / 60).truncatingRemainder(dividingBy: 2) - 1)), o = l - k / 2
        let v: [Double] = switch Int(h / 60) % 6 {
        case 0: [k, x, 0]
        case 1: [x, k, 0]
        case 2: [0, k, x]
        case 3: [0, x, k]
        case 4: [x, 0, k]
        default: [k, 0, x]
        }
        return v.reduce(0) { $0 << 8 | Int((($1 + o) * 255).rounded()) }
    }
}
