import Foundation

/// Palettes et accents choisis par Fab (dev-app, design/themes.md §8.3 et §8.7).
struct Face: Codable, Equatable, Sendable {
    var fond, surface, texte, secondaire: Int
    init(fond: Int, surface: Int, texte: Int, secondaire: Int) { (self.fond, self.surface, self.texte, self.secondaire) = (fond, surface, texte, secondaire) }
}

enum Palette: String, CaseIterable, Identifiable, Sendable {
    case classique, noir, porcelaine, nord, lagon, sauge, corail, pierre
    var id: Self { self }
    var nom: String {
        switch self {
        case .classique: "Classique"
        case .noir: "Noir pur"
        case .porcelaine: "Porcelaine"
        case .nord: "Nord"
        case .lagon: "Lagon"
        case .sauge: "Sauge"
        case .corail: "Corail"
        case .pierre: "Pierre"
        }
    }

    /// nil : couleurs du système macOS.
    func face(sombre: Bool) -> Face? {
        func f(_ a: Int, _ b: Int, _ c: Int, _ d: Int) -> Face { Face(fond: a, surface: b, texte: c, secondaire: d) }
        return switch self {
        case .classique: nil
        case .noir: sombre ? f(0x000000, 0x0E0E10, 0xFFFFFF, 0x8E8E93) : nil
        case .porcelaine: sombre ? f(0x1C1C1E, 0x2C2C2E, 0xF5F5F7, 0x98989D) : f(0xF5F5F7, 0xFFFFFF, 0x1C1C1E, 0x636368)
        case .nord: sombre ? f(0x2E3440, 0x3B4252, 0xECEFF4, 0xA7B1C2) : nil
        case .lagon: sombre ? f(0x1B2B36, 0x263A47, 0xEAF4FA, 0x9DB4C3) : f(0xCFE2EE, 0xE9F3F9, 0x1B2F3D, 0x4D6578)
        case .sauge: sombre ? f(0x535A4F, 0x61685B, 0xF4F6F1, 0xE4E9DF) : f(0xCBD8CB, 0xE2EBE2, 0x1B2A20, 0x46584A)
        case .corail: sombre ? f(0x2D1B16, 0x402A22, 0xFBEDE8, 0xC4A196) : f(0xEBDAD5, 0xE3C5B9, 0x3B2A24, 0x5F4338)
        case .pierre: sombre ? f(0x2B2925, 0x3A3732, 0xF6F1E7, 0xB5AE9F) : f(0xEFE9DE, 0xF8F4EB, 0x1F1D1A, 0x5C584F)
        }
    }
}

enum Accent: String, CaseIterable, Identifiable, Sendable {
    case bleu, glace, lagon, vert, orange, rouge, violet
    var id: Self { self }
    var nom: String { self == .bleu ? "Bleu système" : rawValue.prefix(1).uppercased() + rawValue.dropFirst() }
    /// L'accent, éclairci ou foncé juste assez pour rester visible (3:1) sur la palette.
    func couleur(sombre: Bool, sur face: Face?) -> Int {
        let c = couleur(sombre: sombre)
        guard let face else { return c }
        return Contraste.lisible(c, sur: face, sombre: sombre)
    }

    func couleur(sombre: Bool) -> Int {
        switch self {
        case .bleu: sombre ? 0x4C9FFF : 0x0066D6
        case .glace: sombre ? 0x88C0D0 : 0x486A96
        case .lagon: sombre ? 0x8FBCBB : 0x427D8F
        case .vert: sombre ? 0xA3BE8C : 0x657E50
        case .orange: sombre ? 0xD18A73 : 0xAA6346
        case .rouge: sombre ? 0xCF888F : 0xB35B63
        case .violet: sombre ? 0xB590AF : 0x92698C
        }
    }
}

enum Contraste {
    /// Éclaircit ou fonce juste assez pour atteindre 3:1 sur le fond et la surface.
    static func lisible(_ couleur: Int, sur face: Face, sombre: Bool) -> Int {
        var c = couleur
        for _ in 0..<20 where min(rapport(c, face.fond), rapport(c, face.surface)) < 3 {
            c = melange(c, sombre ? 0xFFFFFF : 0x000000, 0.15)
        }
        return c
    }

    static func melange(_ a: Int, _ b: Int, _ part: Double) -> Int {
        [16, 8, 0].reduce(0) { r, d in
            let v = a >> d & 255
            return r | (v + Int((Double((b >> d & 255) - v) * part).rounded())) << d
        }
    }

    /// Blanc ou presque noir, le plus lisible des deux sur la couleur.
    static func texte(sur c: Int) -> Int { rapport(c, 0xFFFFFF) >= rapport(c, 0x1C1C1E) ? 0xFFFFFF : 0x1C1C1E }

    static func luminance(_ c: Int) -> Double {
        let v = [16, 8, 0].map { d -> Double in
            let x = Double(c >> d & 255) / 255
            return x <= 0.04045 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]
    }

    static func rapport(_ a: Int, _ b: Int) -> Double {
        let (l, m) = (luminance(a), luminance(b))
        return (max(l, m) + 0.05) / (min(l, m) + 0.05)
    }
}

extension Face {
    /// Repère des couleurs de macOS, pour les calculs quand le thème les reprend.
    static func systeme(sombre: Bool) -> Face {
        sombre ? Face(fond: 0x1E1E1E, surface: 0x2A2A2C, texte: 0xF2F2F2, secondaire: 0x98989D)
               : Face(fond: 0xF2F2F2, surface: 0xFFFFFF, texte: 0x1D1D1F, secondaire: 0x6E6E73)
    }
}

/// Reprend les réglages de la version 0.2 (`appearance`, `accent`) sans rien perdre.
enum Reprise {
    static func apparence(mode: String?, accent: String?) -> (mode: String, accent: String, perso: AccentPerso?) {
        let m = mode == "light" ? "clair" : mode == "dark" ? "sombre" : "automatique"
        // Pas de jaune pour la sélection (règle commune) : il devient orange.
        let fournis = ["red": Accent.rouge, "orange": .orange, "yellow": .orange, "green": .vert, "teal": .lagon, "blue": .bleu, "purple": .violet]
        // Couleurs sans équivalent : elles restent, en accent créé.
        let autres = ["indigo": ("Indigo", 0x5856D6), "pink": ("Rose", 0xD6336C), "graphite": ("Graphite", 0x7C7C80)]
        if let (nom, couleur) = accent.flatMap({ autres[$0] }) {
            let p = AccentPerso(nom: nom, couleur: couleur)
            return (m, p.id, p)
        }
        return (m, (accent.flatMap { fournis[$0] } ?? .bleu).rawValue, nil)
    }

    static func taille(_ t: Double?) -> Double { min(max(t ?? 1, 0.8), 1.8) }
}
