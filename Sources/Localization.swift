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
        "freed": ("≈ %@ libérés", "≈ %@ freed"),
        "sortName": ("Trier par nom", "Sort by name"),
        "sortMemory": ("Trier par mémoire", "Sort by memory"),
        "stillOpen": ("Encore ouvertes (documents non enregistrés ?) : %@", "Still open (unsaved documents?): %@"),
        "show": ("Afficher", "Show"),
        "reopenSession": ("Rouvrir la dernière session", "Reopen last session"),
        "reopenN": ("Rouvrir %d", "Reopen %d"),
        "autoQuitMenu": ("Fermeture auto", "Auto-quit"),
        "default": ("Par défaut", "Default"),
        "never": ("Jamais", "Never"),
        "hoursN": ("%d h", "%d h"),
        // Profiles
        "profile": ("Profil", "Profile"),
        "noProfile": ("Aucun profil", "No profile"),
        "saveProfile": ("Enregistrer la sélection comme profil…", "Save selection as profile…"),
        "manageProfiles": ("Gérer les profils…", "Manage profiles…"),
        "profileName": ("Nom du profil", "Profile name"),
        "profilePlaceholder": ("Travail, Jeu, Fin de journée…", "Work, Gaming, End of day…"),
        "quitWithProfile": ("Tout quitter avec le profil", "Quit all with profile"),
        "profilesHelp": ("Un profil mémorise les apps à garder ouvertes. Créez-en un depuis la fenêtre principale : décochez les apps à garder, puis menu Profil → Enregistrer.",
                         "A profile remembers which apps to keep open. Create one from the main window: uncheck the apps to keep, then Profile menu → Save."),
        "keepsN": ("garde %d app(s)", "keeps %d app(s)"),
        "noProfiles": ("Aucun profil pour l'instant.", "No profiles yet."),
        // Dialogs
        "forceTitle": ("Forcer la fermeture de %d app(s) ?", "Force quit %d app(s)?"),
        "forceText": ("Les modifications non enregistrées seront perdues.", "Unsaved changes will be lost."),
        "dontAskAgain": ("Ne plus demander", "Don't ask again"),
        "cancel": ("Annuler", "Cancel"),
        "save": ("Enregistrer", "Save"),
        // Menus
        "about": ("À propos de FabQuit", "About FabQuit"),
        "checkUpdates": ("Rechercher des mises à jour…", "Check for Updates…"),
        "settings": ("Réglages…", "Settings…"),
        "settingsTitle": ("Réglages", "Settings"),
        "hide": ("Masquer FabQuit", "Hide FabQuit"),
        "quitApp": ("Quitter FabQuit", "Quit FabQuit"),
        "edit": ("Édition", "Edit"),
        "cut": ("Couper", "Cut"),
        "copy": ("Copier", "Copy"),
        "paste": ("Coller", "Paste"),
        "window": ("Fenêtre", "Window"),
        "close": ("Fermer", "Close"),
        "open": ("Ouvrir FabQuit", "Open FabQuit"),
        "quitNow": ("Quitter les apps cochées", "Quit checked apps"),
        // Settings
        "version": ("Version", "Version"),
        "general": ("Général", "General"),
        "shortcuts": ("Raccourcis", "Shortcuts"),
        "profiles": ("Profils", "Profiles"),
        "language": ("Langue", "Language"),
        "system": ("Système", "System"),
        "appearance": ("Apparence", "Appearance"),
        "light": ("Clair", "Light"),
        "dark": ("Sombre", "Dark"),
        "accent": ("Couleur", "Color"),
        "tintIcon": ("Icône de l'app à la couleur choisie", "Tint the app icon with this color"),
        "menuBar": ("Afficher dans la barre des menus", "Show in menu bar"),
        "hideDock": ("Masquer l'icône du Dock", "Hide Dock icon"),
        "hideDockHelp": ("Nécessite la barre des menus", "Requires the menu bar icon"),
        "launchAtLogin": ("Ouvrir au démarrage du Mac", "Open at login"),
        "confirmForce": ("Confirmer avant de forcer", "Confirm before force quitting"),
        "autoUpdate": ("Rechercher les mises à jour automatiquement", "Check for updates automatically"),
        "autoQuitEnable": ("Quitter les apps inactives", "Quit inactive apps"),
        "autoQuitAfter": ("Après", "After"),
        "autoQuitHelp": ("Une app est inactive quand elle n'a pas été au premier plan depuis ce délai. Les apps toujours exclues et en arrière-plan ne sont jamais fermées. Clic droit sur une app dans la fenêtre principale pour lui donner son propre délai.",
                         "An app is inactive when it hasn't been in front for this long. Always-excluded and background apps are never quit. Right-click an app in the main window to give it its own delay."),
        "rules": ("Règles par app", "Per-app rules"),
        "noRules": ("Aucune règle : toutes les apps utilisent le délai par défaut.", "No rules: every app uses the default delay."),
        "typeShortcut": ("Tapez le raccourci…", "Type shortcut…"),
        "reset": ("Réinitialiser", "Reset"),
        "resetAll": ("Tout réinitialiser", "Reset all"),
        "recorderHelp": ("Cliquez puis tapez le nouveau raccourci. Échap annule, ⌫ supprime.",
                         "Click, then type the new shortcut. Esc cancels, ⌫ removes it."),
        "none": ("Aucun", "None"),
        // Actions
        "action.open": ("Ouvrir FabQuit (global)", "Open FabQuit (global)"),
        "action.quickQuit": ("Tout quitter sans ouvrir (global)", "Quit all without opening (global)"),
        "action.quit": ("Quitter les apps cochées", "Quit checked apps"),
        "action.force": ("Forcer la fermeture", "Force quit"),
        "action.reopen": ("Rouvrir la dernière session", "Reopen last session"),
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
