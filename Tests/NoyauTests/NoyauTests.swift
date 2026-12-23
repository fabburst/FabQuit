import Foundation
import Testing
@testable import Noyau

@Test func textesLisiblesDansChaquePalette() {
    for p in Palette.allCases {
        for sombre in [false, true] {
            guard let f = p.face(sombre: sombre) else { continue }
            for fond in [f.fond, f.surface] {
                #expect(Contraste.rapport(f.texte, fond) >= 4.5, "\(p) texte, sombre \(sombre)")
                #expect(Contraste.rapport(f.secondaire, fond) >= 4.5, "\(p) secondaire, sombre \(sombre)")
            }
        }
    }
}

@Test func accentsVisiblesSurChaquePalette() {
    for p in Palette.allCases {
        for sombre in [false, true] {
            guard let f = p.face(sombre: sombre) else { continue }
            for a in Accent.allCases {
                for fond in [f.fond, f.surface] { #expect(Contraste.rapport(a.couleur(sombre: sombre, sur: f), fond) >= 3, "\(a) sur \(p), sombre \(sombre)") }
            }
        }
    }
}

@Test func themeDeriveDUnFondResteLisible() {
    for fond in [0xD9CBE8, 0x222228, 0xE8C46A, 0x000000, 0xFFFFFF, 0x777777] {
        let t = ThemePerso.deriver(nom: "t", fond: fond)
        for f in [t.clair, t.sombre] {
            for x in [f.texte, f.secondaire] { #expect(min(Contraste.rapport(x, f.fond), Contraste.rapport(x, f.surface)) >= 4.5, "\(String(fond, radix: 16))") }
        }
        #expect(Contraste.luminance(t.clair.fond) > Contraste.luminance(t.sombre.fond))
    }
    // La couleur choisie est gardée dans le mode qui lui ressemble.
    #expect(ThemePerso.deriver(nom: "t", fond: 0xD9CBE8).clair.fond == 0xD9CBE8)
    #expect(ThemePerso.deriver(nom: "t", fond: 0x222228).sombre.fond == 0x222228)
}

@Test func trioDeCouleurs() {
    for c in [[0xC2577A], [0xC2577A, 0x2F7F8F], [0xC2577A, 0x2F7F8F, 0xE8C46A]] {
        let p = ThemePerso.propositions(c)
        #expect(p.count == 3)
        #expect(Set(p.map(\.theme.nom)).count == 3)
        #expect(Set(p.map(\.theme.id)).count == 3)
        #expect(p.allSatisfy { c.contains($0.accent) })
    }
    #expect(ThemePerso.propositions([]).isEmpty)
    #expect(NomCouleur.proche(0xC3587B) == "Framboise")
}

@Test func themeEnregistreEtRetrouve() throws {
    let t = ThemePerso.deriver(nom: "Lavande", fond: 0xD9CBE8)
    let lus = ThemePerso.lire(try JSONEncoder().encode([t]))
    #expect(lus == [t])
    #expect(ThemePerso.lire(Data()) == [])
    #expect(Selection.face(t.id, perso: lus, sombre: false) == t.clair)
    #expect(Selection.face("pierre", perso: lus, sombre: false) == Palette.pierre.face(sombre: false))
    #expect(Selection.face("disparu", perso: lus, sombre: false) == nil)
    let a = AccentPerso(nom: "Rose", couleur: 0xC2577A)
    #expect(Selection.accent(a.id, perso: [a], sombre: false) == 0xC2577A)
    #expect(Selection.accent("violet", perso: [a], sombre: true) == Accent.violet.couleur(sombre: true))
    #expect(Selection.accent("disparu", perso: [], sombre: false) == Accent.bleu.couleur(sombre: false))
}

@Test func anciensReglagesRepris() {
    let neuf = Reprise.apparence(mode: nil, accent: nil)
    #expect(neuf.mode == "automatique" && neuf.accent == "bleu" && neuf.perso == nil)
    #expect(Reprise.apparence(mode: "light", accent: nil).mode == "clair")
    #expect(Reprise.apparence(mode: "dark", accent: nil).mode == "sombre")
    #expect(Reprise.apparence(mode: "system", accent: nil).mode == "automatique")
    for (ancien, nouveau) in [("red", "rouge"), ("orange", "orange"), ("yellow", "orange"), ("green", "vert"), ("teal", "lagon"), ("blue", "bleu"), ("purple", "violet")] {
        let r = Reprise.apparence(mode: nil, accent: ancien)
        #expect(r.accent == nouveau && r.perso == nil, "\(ancien)")
    }
}

@Test func couleursSansEquivalentGardeesEnAccentPerso() throws {
    for (ancien, nom) in [("indigo", "Indigo"), ("pink", "Rose"), ("graphite", "Graphite")] {
        let r = Reprise.apparence(mode: nil, accent: ancien)
        let p = try #require(r.perso)
        #expect(r.accent == p.id && p.nom == nom)
    }
}

@Test func tailleDuTexteBornee() {
    #expect(Reprise.taille(nil) == 1)
    #expect(Reprise.taille(0.2) == 0.8)
    #expect(Reprise.taille(1.3) == 1.3)
    #expect(Reprise.taille(4) == 1.8)
}

@Test func accentPersoEnregistreEtRetrouve() throws {
    let a = AccentPerso(nom: "Rose", couleur: 0xC2577A)
    #expect(AccentPerso.lire(try JSONEncoder().encode([a])) == [a])
    #expect(AccentPerso.lire(Data()) == [])
}
