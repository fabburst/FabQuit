import AppKit
import SwiftUI

/// Fenêtre des Réglages : barre latérale sur toute la hauteur et titre de la section en haut de la page.
@MainActor
func fenetreReglages(_ vue: SettingsView) -> NSWindow {
    let hote = NSHostingController(rootView: vue)
    hote.sceneBridgingOptions = [.toolbars, .title]
    let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 860, height: 620),
                     styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView], backing: .buffered, defer: false)
    w.isReleasedWhenClosed = false
    w.titlebarAppearsTransparent = true
    w.toolbarStyle = .unified
    w.contentViewController = hote
    w.setContentSize(NSSize(width: 860, height: 620))
    return w
}
