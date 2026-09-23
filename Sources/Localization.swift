import Foundation

/// Tiny in-app localization so the language can be switched live from Settings.
enum L {
    static var isFrench: Bool {
        switch Prefs.shared.language {
        case "fr": return true
        case "en": return false
        default: return Locale.preferredLanguages.first?.hasPrefix("fr") ?? false
        }
    }

    static func t(_ key: String) -> String {
        guard let pair = strings[key] else { return key }
        return isFrench ? pair.fr : pair.en
    }

    static func f(_ key: String, _ args: CVarArg...) -> String {
        String(format: t(key), arguments: args)
    }

    private static let strings: [String: (fr: String, en: String)] = [
        // Main window
        "toQuitCount": ("%d/%d à quitter", "%d/%d to quit"),
        "search": ("Rechercher", "Search"),
        "background": ("Arrière-plan", "Background"),
        "alwaysExclude": ("Toujours exclure", "Always exclude"),
        "alwaysExcluded": ("TOUJOURS EXCLUES", "ALWAYS EXCLUDED"),
        "remove": ("Retirer", "Remove"),
        "force": ("Forcer", "Force"),
        "quitN": ("Quitter %d", "Quit %d"),
        "statusForced": ("%d app(s) forcée(s)", "%d app(s) force quit"),
        "statusQuitting": ("%d app(s) en cours de fermeture", "Quitting %d app(s)"),
        "hint": ("%@ : ouvrir partout", "%@: open from anywhere"),
        // Menus
        "about": ("À propos de QuitAll", "About QuitAll"),
        "settings": ("Réglages…", "Settings…"),
        "settingsTitle": ("Réglages", "Settings"),
        "hide": ("Masquer QuitAll", "Hide QuitAll"),
        "quitApp": ("Quitter QuitAll", "Quit QuitAll"),
        "edit": ("Édition", "Edit"),
        "cut": ("Couper", "Cut"),
        "copy": ("Copier", "Copy"),
        "paste": ("Coller", "Paste"),
        "window": ("Fenêtre", "Window"),
        "close": ("Fermer", "Close"),
        "open": ("Ouvrir QuitAll", "Open QuitAll"),
        "quitNow": ("Quitter les apps cochées", "Quit checked apps"),
        // Settings
        "general": ("Général", "General"),
        "shortcuts": ("Raccourcis", "Shortcuts"),
        "language": ("Langue", "Language"),
        "system": ("Système", "System"),
        "appearance": ("Apparence", "Appearance"),
        "light": ("Clair", "Light"),
        "dark": ("Sombre", "Dark"),
        "accent": ("Couleur", "Color"),
        "menuBar": ("Afficher dans la barre des menus", "Show in menu bar"),
        "hideDock": ("Masquer l'icône du Dock", "Hide Dock icon"),
        "hideDockHelp": ("Nécessite la barre des menus", "Requires the menu bar icon"),
        "typeShortcut": ("Tapez le raccourci…", "Type shortcut…"),
        "reset": ("Réinitialiser", "Reset"),
        "resetAll": ("Tout réinitialiser", "Reset all"),
        "recorderHelp": ("Cliquez puis tapez le nouveau raccourci. Échap annule.",
                         "Click, then type the new shortcut. Esc cancels."),
        "none": ("Aucun", "None"),
        // Actions
        "action.open": ("Ouvrir QuitAll (global)", "Open QuitAll (global)"),
        "action.quit": ("Quitter les apps cochées", "Quit checked apps"),
        "action.force": ("Forcer la fermeture", "Force quit"),
        "action.checkAll": ("Tout cocher", "Check all"),
        "action.uncheckAll": ("Tout décocher", "Uncheck all"),
        "action.refresh": ("Rafraîchir", "Refresh"),
        "action.search": ("Rechercher", "Search"),
        // Colors
        "color.red": ("Rouge", "Red"), "color.orange": ("Orange", "Orange"),
        "color.yellow": ("Jaune", "Yellow"), "color.green": ("Vert", "Green"),
        "color.teal": ("Turquoise", "Teal"), "color.blue": ("Bleu", "Blue"),
        "color.indigo": ("Indigo", "Indigo"), "color.purple": ("Violet", "Purple"),
        "color.pink": ("Rose", "Pink"), "color.graphite": ("Graphite", "Graphite"),
    ]
}
