// Draws the icon of Luru, an L with the thing it found, into assets/icons.
// Run from the top folder: swift design/draw_icon.swift
import AppKit
import SwiftUI

let folder = "assets/icons/"
let top = NSColor(srgbRed: 0x3D / 255, green: 0x86 / 255, blue: 0xF7 / 255, alpha: 1)
let bottom = NSColor(srgbRed: 0x0B / 255, green: 0x35 / 255, blue: 0x91 / 255, alpha: 1)

/// The mark in a box of 64 by 64, y pointing down.
func mark(_ color: String) -> String {
    """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" fill="none">
      <path d="M18 13v25a11 11 0 0 0 11 11h19" stroke="\(color)" stroke-width="11" stroke-linecap="round"/>
      <circle cx="42" cy="24" r="9" fill="\(color)"/>
    </svg>

    """
}

/// `margin`: the empty edge that macOS wants around an icon, as a part of its size.
func icon(_ size: Int, margin: CGFloat, to name: String) {
    let picture = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: picture)
    NSGraphicsContext.current!.imageInterpolation = .high
    let edge = CGFloat(size) * margin
    let body = NSRect(x: 0, y: 0, width: size, height: size).insetBy(dx: edge, dy: edge)
    let shape = RoundedRectangle(cornerRadius: body.width * 0.225, style: .continuous).path(in: body)
    NSGradient(starting: bottom, ending: top)!.draw(in: NSBezierPath(cgPath: shape.cgPath), angle: 90)
    let inset = body.width * 0.11
    NSImage(data: Data(mark("#ffffff").utf8))!.draw(in: body.insetBy(dx: inset, dy: inset))
    try! picture.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: folder + name))
}

icon(1024, margin: 100.0 / 1024, to: "luru-1024.png")
for (size, name) in [(256, "gunwale-256.png"), (128, "gunwale-128.png"), (48, "gunwale-48.png"), (64, "logo-64.png"), (32, "logo-32.png")] {
    icon(size, margin: 0, to: name)
}
for name in ["ship-mark.svg", "ship-mark-small.svg"] {
    try! mark("#eef1f6").write(toFile: folder + name, atomically: true, encoding: .utf8)
}
