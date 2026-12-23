# FabQuit

<p align="center"><img src="docs/icon.png" width="128" alt="FabQuit icon"></p>

<p align="center"><b>Quit every running app on your Mac in one click — except the ones you keep.</b><br>
Free, open source, menu bar or Dock, English &amp; French.</p>

<p align="center"><b><a href="#english">English</a> · <a href="#français">Français</a></b></p>

<p align="center"><img src="docs/main.png" width="340" alt="FabQuit main window listing running apps with their memory use"> <img src="docs/settings-autoquit.png" width="430" alt="FabQuit auto-quit settings with per-app rules"></p>

> **État au 23-12-2026** — version **0.3** publiée dans FabStore (macOS 26 ou plus récent). Les canaux Homebrew, zip `FabQuit-v….zip` et mise à jour Sparkle restent en **0.2.0** : la clé de signature Sparkle n'est pas disponible sur la machine de publication.

---

## English

FabQuit lists every running app — including background and menu bar apps — with the memory each one uses, and quits them all at once, except the ones you choose to keep. Handy at the end of the day, before a presentation, a game, a video call, or when your Mac feels slow.

### Features

- **Everything is checked by default**: uncheck what you keep this time, press ↩.
- **Background apps included** (menu bar apps, helpers).
- **Always exclude**: hover an app and click the pin — it is never quit again.
- **Profiles** (“Work”, “Gaming”, “End of day”…) remembering which apps to keep.
- **Memory per app** (helpers included), sort by memory, and how much memory quitting will free.
- **Auto-quit inactive apps** after 1–24 h in the background, with per-app rules (right-click an app).
- **Reopen the last session** in one click.
- **Unsaved documents**: apps still open after quitting (usually a “Save changes?” dialog) are flagged, and force quit asks for confirmation.
- **Menu bar mode**, optionally without a Dock icon, and **open at login**.
- **Global shortcuts**: ⌃⌥Q opens FabQuit, ⌃⌥⇧Q quits everything without opening the window. **Every shortcut is customisable.**
- **Appearance**: automatic, light or dark; 8 themes and your own; 7 accent colours and your own; font and text size. The Dock icon follows the accent you pick.
- **Automatic updates** (Sparkle).
- Finder, Dock, Control Center and every process under `/System/` are always protected.
- **No permission needed**: no Accessibility, no Automation, no network except update checks.

### Install

**Homebrew** (recommended):

```sh
brew install --cask fabburst/tap/fabquit
```

**Manual**: download the latest `FabQuit-v….zip` from [Releases](https://github.com/fabburst/FabQuit/releases/latest), unzip it and move `FabQuit.app` to `/Applications`.

> [!WARNING]
> FabQuit is **not notarized by Apple** (no paid developer account), so after a manual download macOS Gatekeeper refuses to open it with a plain double-click.
> - **Right-click (or Control-click) the app → Open → Open**, or *System Settings → Privacy & Security → Open Anyway*. Only once.
> - Or use **[Sentinel](https://github.com/alienator88/Sentinel)** (free, open source): drag `FabQuit.app` onto it to remove the quarantine. `brew install alienator88/homebrew-cask/sentinel-app`
>
> The Homebrew install removes the quarantine for you.

### Default shortcuts

| Shortcut | Action |
|---|---|
| ⌃⌥Q | Open FabQuit (global) |
| ⌃⌥⇧Q | Quit all checked apps without opening the window (global) |
| ↩ | Quit checked apps |
| ⇧⌘↩ | Force quit checked apps |
| ⇧⌘Z | Reopen last session |
| ⌘A / ⇧⌘A | Check all / uncheck all |
| ⌘R | Refresh |
| ⌘F | Search |
| ⌘, | Settings |

### FAQ

**How do I quit all apps at once on a Mac?** macOS has no built-in “quit all” command. FabQuit adds one: press ⌃⌥⇧Q or click *Quit* in its window.

**Will I lose unsaved work?** No — the normal *Quit* asks each app politely, exactly like ⌘Q, so apps with unsaved documents show their own save dialog; FabQuit then tells you which apps are still open. Only *Force* kills apps, and it asks first.

**Does it close menu bar and background apps?** Yes, they are listed with a *Background* label. Uncheck or pin the ones you want to keep.

**Is it free?** Yes, MIT-licensed, no tracking.

### Build from source

Only the Command Line Tools are needed (no Xcode):

```sh
./build.sh      # build/FabQuit.app, universal arm64 + x86_64
./release.sh    # maintainer only: GitHub release + appcast + Homebrew cask
```

Requires macOS 26 or later. Tests: `./scripts/test.sh`.

### Similar projects

[Poof](https://github.com/Inspiractus01/poof) ·
[AutoQuit](https://github.com/treelazy888/AutoQuit) ·
[nuke](https://github.com/rickhallett/nuke) (command line) ·
[QuitAll by raja045](https://github.com/raja045/QuitAll) (Automator).

### License

[MIT](LICENSE) © fabburst

---

## Français

FabQuit liste toutes les apps ouvertes — y compris en arrière-plan et dans la barre des menus — avec la mémoire utilisée par chacune, et les quitte toutes d'un coup, sauf celles que vous gardez. Pratique en fin de journée, avant une présentation, un jeu, une visio, ou quand le Mac rame.

### Fonctionnalités

- **Tout est coché par défaut** : décochez ce que vous gardez cette fois, appuyez sur ↩.
- **Apps en arrière-plan incluses** (barre des menus, helpers).
- **Toujours exclure** : survolez une app et cliquez sur l'épingle — elle ne sera plus jamais quittée.
- **Profils** (« Travail », « Jeu », « Fin de journée »…) qui mémorisent les apps à garder.
- **Mémoire par app** (helpers compris), tri par mémoire, et mémoire libérée estimée.
- **Fermeture automatique des apps inactives** après 1 à 24 h en arrière-plan, avec règles par app (clic droit sur une app).
- **Rouvrir la dernière session** en un clic.
- **Documents non enregistrés** : les apps encore ouvertes après la fermeture (en général un dialogue « Enregistrer ? ») sont signalées, et « Forcer » demande confirmation.
- **Mode barre des menus**, avec ou sans icône dans le Dock, et **ouverture au démarrage**.
- **Raccourcis globaux** : ⌃⌥Q ouvre FabQuit, ⌃⌥⇧Q quitte tout sans ouvrir la fenêtre. **Tous les raccourcis sont personnalisables.**
- **Apparence** : automatique, claire ou sombre ; 8 thèmes et les vôtres ; 7 accents et les vôtres ; police et taille du texte. L'icône du Dock suit l'accent choisi.
- **Mises à jour automatiques** (Sparkle).
- Finder, Dock, Centre de contrôle et tous les processus sous `/System/` sont toujours protégés.
- **Aucune autorisation demandée** : ni Accessibilité, ni Automatisation, pas de réseau sauf la recherche de mises à jour.

### Installation

**Homebrew** (recommandé) :

```sh
brew install --cask fabburst/tap/fabquit
```

**Manuelle** : téléchargez le dernier `FabQuit-v….zip` depuis les [Releases](https://github.com/fabburst/FabQuit/releases/latest), dézippez et déplacez `FabQuit.app` dans `/Applications`.

> [!WARNING]
> FabQuit **n'est pas notarisée par Apple** (pas de compte développeur payant) : après un téléchargement manuel, Gatekeeper refuse de l'ouvrir avec un simple double-clic.
> - **Clic droit (ou Ctrl-clic) sur l'app → Ouvrir → Ouvrir**, ou *Réglages Système → Confidentialité et sécurité → Ouvrir quand même*. Une seule fois.
> - Ou utilisez **[Sentinel](https://github.com/alienator88/Sentinel)** (gratuit, open source) : glissez `FabQuit.app` dessus pour retirer la quarantaine. `brew install alienator88/homebrew-cask/sentinel-app`
>
> L'installation Homebrew retire la quarantaine pour vous.

### Raccourcis par défaut

| Raccourci | Action |
|---|---|
| ⌃⌥Q | Ouvrir FabQuit (global) |
| ⌃⌥⇧Q | Quitter les apps cochées sans ouvrir la fenêtre (global) |
| ↩ | Quitter les apps cochées |
| ⇧⌘↩ | Forcer la fermeture des apps cochées |
| ⇧⌘Z | Rouvrir la dernière session |
| ⌘A / ⇧⌘A | Tout cocher / tout décocher |
| ⌘R | Rafraîchir |
| ⌘F | Rechercher |
| ⌘, | Réglages |

### FAQ

**Comment quitter toutes les apps d'un coup sur Mac ?** macOS n'a pas de commande « tout quitter ». FabQuit en ajoute une : ⌃⌥⇧Q, ou le bouton *Quitter* de sa fenêtre.

**Vais-je perdre mon travail non enregistré ?** Non — *Quitter* demande poliment à chaque app de se fermer, exactement comme ⌘Q : les apps avec des documents non enregistrés affichent leur propre dialogue, et FabQuit vous signale celles restées ouvertes. Seul *Forcer* tue les apps, et il demande d'abord.

**Ferme-t-elle les apps de la barre des menus et en arrière-plan ?** Oui, elles sont listées avec l'étiquette *Arrière-plan*. Décochez ou épinglez celles à garder.

**C'est gratuit ?** Oui, licence MIT, aucun pistage.

### Compiler depuis les sources

Seuls les Command Line Tools sont nécessaires (pas Xcode) :

```sh
./build.sh      # build/FabQuit.app, universelle arm64 + x86_64
./release.sh    # mainteneur : release GitHub + appcast + cask Homebrew
```

Nécessite macOS 26 ou plus récent. Tests : `./scripts/test.sh`.

### Projets similaires

[Poof](https://github.com/Inspiractus01/poof) ·
[AutoQuit](https://github.com/treelazy888/AutoQuit) ·
[nuke](https://github.com/rickhallett/nuke) (ligne de commande) ·
[QuitAll de raja045](https://github.com/raja045/QuitAll) (Automator).

### Licence

[MIT](LICENSE) © fabburst
