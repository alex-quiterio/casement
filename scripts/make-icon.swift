// Renders Support/AppIcon.icns: a gradient squircle with a split window.
// Run: swift scripts/make-icon.swift
import AppKit

func render(_ px: Int) -> Data {
    let s = CGFloat(px)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    // macOS icon grid: 824/1024 body with rounded corners.
    let inset = s * 100 / 1024
    let body = NSRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let squircle = NSBezierPath(roundedRect: body, xRadius: body.width * 0.225, yRadius: body.width * 0.225)
    NSGradient(colors: [NSColor(red: 0.42, green: 0.33, blue: 1, alpha: 1),
                        NSColor(red: 0.13, green: 0.76, blue: 0.96, alpha: 1)])!
        .draw(in: squircle, angle: -45)

    // A window frame with its left half lit.
    let w = body.insetBy(dx: body.width * 0.18, dy: body.height * 0.24)
    let frame = NSBezierPath(roundedRect: w, xRadius: w.width * 0.08, yRadius: w.width * 0.08)
    NSColor.white.withAlphaComponent(0.22).setFill(); frame.fill()
    NSColor.white.setStroke(); frame.lineWidth = s * 0.022; frame.stroke()

    let gap = s * 0.022
    let left = NSRect(x: w.minX + gap * 1.6, y: w.minY + gap * 1.6,
                      width: w.width / 2 - gap * 2.4, height: w.height - gap * 3.2)
    NSColor.white.setFill()
    NSBezierPath(roundedRect: left, xRadius: w.width * 0.045, yRadius: w.width * 0.045).fill()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let iconset = URL(fileURLWithPath: "build/AppIcon.iconset")
try? FileManager.default.removeItem(at: iconset)
try! FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    try! render(size).write(to: iconset.appendingPathComponent("icon_\(size)x\(size).png"))
    try! render(size * 2).write(to: iconset.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
