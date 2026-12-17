// Draws the app icon: the red AH mark on an ink rounded square, in the macOS icon grid.
// Usage: swift make-icon.swift <ah-icon.png> <out-1024.png>
import AppKit

let args = CommandLine.arguments
guard args.count == 3, let mark = NSImage(contentsOfFile: args[1]) else { print("usage: make-icon <mark.png> <out.png>"); exit(1) }
let S = 1024.0
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S), bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let box = NSRect(x: 100, y: 100, width: 824, height: 824)
let shape = NSBezierPath(roundedRect: box, xRadius: 185, yRadius: 185)

// soft shadow under the tile
let sh = NSShadow(); sh.shadowColor = NSColor.black.withAlphaComponent(0.35); sh.shadowBlurRadius = 24; sh.shadowOffset = NSSize(width: 0, height: -10)
NSGraphicsContext.saveGraphicsState(); sh.set(); NSColor.black.setFill(); shape.fill(); NSGraphicsContext.restoreGraphicsState()

// ink tile with a red glow, like the studio's Framer background
NSGraphicsContext.saveGraphicsState()
shape.addClip()
NSGradient(colors: [NSColor(red: 0.16, green: 0.16, blue: 0.18, alpha: 1), NSColor(red: 0.07, green: 0.07, blue: 0.08, alpha: 1)])!.draw(in: box, angle: -90)
NSGradient(colors: [NSColor(red: 0.90, green: 0.14, blue: 0.16, alpha: 0.45), NSColor(red: 0.90, green: 0.14, blue: 0.16, alpha: 0)])!
    .draw(in: NSBezierPath(ovalIn: box.insetBy(dx: -120, dy: -120)), relativeCenterPosition: NSPoint(x: 0, y: -0.35))
NSColor.white.withAlphaComponent(0.10).setStroke()
let rim = NSBezierPath(roundedRect: box.insetBy(dx: 2, dy: 2), xRadius: 183, yRadius: 183); rim.lineWidth = 4; rim.stroke()
NSGraphicsContext.restoreGraphicsState()

// the AH mark, centred
let w = 560.0, h = w * mark.size.height / mark.size.width
mark.draw(in: NSRect(x: (S - w) / 2, y: (S - h) / 2 + 6, width: w, height: h))
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: args[2]))
