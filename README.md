# QuitAll

<p align="center"><img src="docs/icon.png" width="128" alt="QuitAll icon"></p>

**[English](#english) · [Français](#français)**

<p align="center"><img src="docs/main.png" width="360" alt="QuitAll main window"> <img src="docs/settings.png" width="400" alt="QuitAll settings"></p>

---

## English

A minimal macOS app that lists every running app — including background and menu bar apps — and quits them all in one go, except the ones you choose to keep.

### Features

- **Everything is checked by default**: uncheck what you want to keep for this time, then press ↩.
- **Background apps included** (menu bar apps, helpers), shown at the bottom with a *Background* label.
- **Always exclude**: hover an app and click the pin — it is never quit again, even after a restart.
- **Force quit** for apps that refuse to close.
- **Menu bar mode**, with an option to hide the Dock icon.
- **Global shortcut** (⌃⌥Q by default) to open QuitAll from anywhere.
- **Every shortcut can be customised** in Settings (⌘,).
- **Light / dark / automatic appearance** and **10 accent colours**.
- **English and French**, switchable live.
- Finder, Dock, Control Center and every process under `/System/` are always protected.

### Default shortcuts

| Shortcut | Action |
|---|---|
| ⌃⌥Q | Open QuitAll (global) |
| ↩ | Quit checked apps |
| ⇧⌘↩ | Force quit checked apps |
| ⌘A / ⇧⌘A | Check all / uncheck all |
| ⌘R | Refresh |
| ⌘F | Search |
| ⌘, | Settings |

### Install

1. Download `QuitAll-v0.1.0.zip` from [Releases](../../releases), unzip it and move `QuitAll.app` to `/Applications`.
2. Open it.

> [!WARNING]
> QuitAll is **not notarized by Apple** (no paid developer account), so macOS Gatekeeper will refuse to open it with a plain double-click.
> - **Right-click (or Control-click) the app → Open → Open**, or go to *System Settings → Privacy & Security → Open Anyway*. You only need to do this once.
> - Or use **[Sentinel](https://github.com/alienator88/Sentinel)** (free, open source): drag `QuitAll.app` onto it to remove the quarantine in one step. `brew install alienator88/homebrew-cask/sentinel-app`

QuitAll needs **no permission** at all: quitting apps goes through the public `NSRunningApplication` API, and the global shortcut through Carbon hotkeys (no Accessibility access).

### Build from source

Only the Command Line Tools are needed (no Xcode):

```sh
./build.sh           # produces build/QuitAll.app (universal arm64 + x86_64)
```

Requires macOS 14 or later.

### Similar projects

Other people had the same idea — have a look if QuitAll doesn't fit your needs:
[Poof](https://github.com/Inspiractus01/poof) (menu bar, idle rules) ·
[AutoQuit](https://github.com/treelazy888/AutoQuit) (auto-quits idle apps) ·
[nuke](https://github.com/rickhallett/nuke) (command line) ·
[QuitAll by raja045](https://github.com/raja045/QuitAll) (Automator).

### License

[MIT](LICENSE) © fabburst

---

## Français

Une app macOS minimaliste qui liste toutes les apps ouvertes — y compris celles en arrière-plan et dans la barre des menus — et les quitte toutes d'un coup, sauf celles que vous choisissez de garder.

### Fonctionnalités

- **Tout est coché par défaut** : décochez ce que vous gardez pour cette fois, puis appuyez sur ↩.
- **Apps en arrière-plan incluses** (barre des menus, helpers), affichées en bas avec l'étiquette *Arrière-plan*.
- **Toujours exclure** : survolez une app et cliquez sur l'épingle — elle ne sera plus jamais quittée, même après un redémarrage.
- **Forcer** la fermeture des apps qui refusent de se fermer.
- **Mode barre des menus**, avec option pour masquer l'icône du Dock.
- **Raccourci global** (⌃⌥Q par défaut) pour ouvrir QuitAll depuis n'importe où.
- **Tous les raccourcis sont personnalisables** dans les Réglages (⌘,).
- **Apparence claire / sombre / automatique** et **10 couleurs d'accent**.
- **Français et anglais**, changement à la volée.
- Finder, Dock, Centre de contrôle et tous les processus sous `/System/` sont toujours protégés.

### Raccourcis par défaut

| Raccourci | Action |
|---|---|
| ⌃⌥Q | Ouvrir QuitAll (global) |
| ↩ | Quitter les apps cochées |
| ⇧⌘↩ | Forcer la fermeture des apps cochées |
| ⌘A / ⇧⌘A | Tout cocher / tout décocher |
| ⌘R | Rafraîchir |
| ⌘F | Rechercher |
| ⌘, | Réglages |

### Installation

1. Téléchargez `QuitAll-v0.1.0.zip` depuis les [Releases](../../releases), dézippez et déplacez `QuitAll.app` dans `/Applications`.
2. Ouvrez-la.

> [!WARNING]
> QuitAll **n'est pas notarisée par Apple** (pas de compte développeur payant) : Gatekeeper refusera de l'ouvrir avec un simple double-clic.
> - **Clic droit (ou Ctrl-clic) sur l'app → Ouvrir → Ouvrir**, ou *Réglages Système → Confidentialité et sécurité → Ouvrir quand même*. À faire une seule fois.
> - Ou utilisez **[Sentinel](https://github.com/alienator88/Sentinel)** (gratuit, open source) : glissez `QuitAll.app` dessus pour retirer la quarantaine en une étape. `brew install alienator88/homebrew-cask/sentinel-app`

QuitAll ne demande **aucune autorisation** : la fermeture des apps passe par l'API publique `NSRunningApplication`, et le raccourci global par les hotkeys Carbon (pas d'accès Accessibilité).

### Compiler depuis les sources

Seuls les Command Line Tools sont nécessaires (pas Xcode) :

```sh
./build.sh           # produit build/QuitAll.app (universelle arm64 + x86_64)
```

Nécessite macOS 14 ou plus récent.

### Projets similaires

D'autres ont eu la même idée — jetez-y un œil si QuitAll ne vous convient pas :
[Poof](https://github.com/Inspiractus01/poof) (barre des menus, règles d'inactivité) ·
[AutoQuit](https://github.com/treelazy888/AutoQuit) (ferme les apps inactives) ·
[nuke](https://github.com/rickhallett/nuke) (ligne de commande) ·
[QuitAll de raja045](https://github.com/raja045/QuitAll) (Automator).

### Licence

[MIT](LICENSE) © fabburst
