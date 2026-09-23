Universal build (Apple Silicon + Intel), macOS 14+. **QuitAll is now FabQuit.**

**EN — New in this version**
- Open at login
- Auto-quit apps that haven't been in front for 1–24 h, with per-app rules (right-click an app)
- Profiles (“Work”, “Gaming”…) that remember which apps to keep
- Quit everything without opening the window: global shortcut ⌃⌥⇧Q or the menu bar icon
- Memory used by each app (helpers included), sort by memory, estimated memory freed
- Reopen the last session
- Warning when apps stay open after quitting (unsaved documents), confirmation before force quit
- Automatic updates (Sparkle) and Homebrew install
- App icon follows the chosen accent colour

**FR — Nouveautés**
- Ouverture au démarrage du Mac
- Fermeture automatique des apps restées en arrière-plan 1 à 24 h, avec règles par app (clic droit sur une app)
- Profils (« Travail », « Jeu »…) qui mémorisent les apps à garder
- Tout quitter sans ouvrir la fenêtre : raccourci global ⌃⌥⇧Q ou icône de la barre des menus
- Mémoire utilisée par chaque app (helpers compris), tri par mémoire, estimation de la mémoire libérée
- Rouvrir la dernière session
- Alerte quand des apps restent ouvertes (documents non enregistrés), confirmation avant de forcer
- Mises à jour automatiques (Sparkle) et installation via Homebrew
- L'icône de l'app prend la couleur choisie

**Install / Installation**

```sh
brew install --cask fabburst/tap/fabquit
```

> [!WARNING]
> **EN** — FabQuit is **not notarized by Apple**. If you download the zip, Gatekeeper will block a plain double-click: **right-click → Open → Open** (once), or drag the app onto **[Sentinel](https://github.com/alienator88/Sentinel)** to remove the quarantine. The Homebrew install does this for you.
>
> **FR** — FabQuit **n'est pas notarisée par Apple**. Si vous téléchargez le zip, Gatekeeper bloquera le double-clic : **clic droit → Ouvrir → Ouvrir** (une seule fois), ou glissez l'app sur **[Sentinel](https://github.com/alienator88/Sentinel)** pour retirer la quarantaine. L'installation Homebrew s'en charge.

SHA-256: `@SHA@`
