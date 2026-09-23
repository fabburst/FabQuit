import AppKit

/// Draws the FabQuit icon (gradient squircle + power symbol) in any accent colour.
/// Shared by the app (live Dock icon) and tools/mkicon (the .icns shipped in the bundle).
enum IconRenderer {
    static func draw(size s: CGFloat, accent: NSColor) {
        let base = accent.usingColorSpace(.sRGB) ?? accent
        let top = base.blended(withFraction: 0.3, of: .white) ?? base
        let bottom = base.blended(withFraction: 0.2, of: .black) ?? base

        let inset = s * 0.1
        let rect = NSRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
        let path = NSBezierPath(roundedRect: rect, xRadius: rect.width * 0.225, yRadius: rect.width * 0.225)

        NSGraphicsContext.saveGraphicsState()
        let shadow = NSShadow()
        shadow.shadowColor = .black.withAlphaComponent(0.3)
        shadow.shadowBlurRadius = s * 0.02
        shadow.shadowOffset = NSSize(width: 0, height: -s * 0.01)
        shadow.set()
        NSGradient(starting: top, ending: bottom)!.draw(in: path, angle: -90)
        NSGraphicsContext.restoreGraphicsState()

        let cfg = NSImage.SymbolConfiguration(pointSize: s * 0.42, weight: .bold)
            .applying(.init(paletteColors: [.white]))
        if let sym = NSImage(systemSymbolName: "power", accessibilityDescription: nil)?.withSymbolConfiguration(cfg) {
            let sz = sym.size
            sym.draw(in: NSRect(x: (s - sz.width) / 2, y: (s - sz.height) / 2, width: sz.width, height: sz.height))
        }
    }

    static func image(accent: NSColor, size: CGFloat = 512) -> NSImage {
        NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
            draw(size: size, accent: accent); return true
        }
    }

    static func png(accent: NSColor, pixels: Int) -> Data {
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
                                   samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                                   bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        draw(size: CGFloat(pixels), accent: accent)
        NSGraphicsContext.restoreGraphicsState()
        return rep.representation(using: .png, properties: [:])!
    }
}
