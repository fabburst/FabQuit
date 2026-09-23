import AppKit

// Writes <out>/AppIcon.iconset with the default (red) icon; build.sh turns it into AppIcon.icns.
let set = CommandLine.arguments[1] + "/AppIcon.iconset"
try? FileManager.default.createDirectory(atPath: set, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try! IconRenderer.png(accent: .systemRed, pixels: base).write(to: URL(fileURLWithPath: "\(set)/icon_\(base)x\(base).png"))
    try! IconRenderer.png(accent: .systemRed, pixels: base * 2).write(to: URL(fileURLWithPath: "\(set)/icon_\(base)x\(base)@2x.png"))
}
