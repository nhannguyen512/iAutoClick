import AppKit
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let assets = root.appendingPathComponent("Assets", isDirectory: true)
let iconset = assets.appendingPathComponent("AppIcon.iconset", isDirectory: true)
let icon1024 = assets.appendingPathComponent("AppIcon-1024.png")

try? FileManager.default.removeItem(at: iconset)
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size)

image.lockFocus()

let rect = NSRect(origin: .zero, size: size)
let base = NSBezierPath(roundedRect: rect.insetBy(dx: 44, dy: 44), xRadius: 220, yRadius: 220)
let gradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.08, green: 0.35, blue: 0.95, alpha: 1.0),
    NSColor(calibratedRed: 0.00, green: 0.70, blue: 0.78, alpha: 1.0)
])
gradient?.draw(in: base, angle: 315)

NSColor.white.withAlphaComponent(0.16).setStroke()
base.lineWidth = 8
base.stroke()

let glow = NSBezierPath(ovalIn: NSRect(x: 182, y: 626, width: 500, height: 260))
NSColor.white.withAlphaComponent(0.18).setFill()
glow.fill()

let crosshair = NSBezierPath()
crosshair.lineCapStyle = .round
crosshair.lineJoinStyle = .round
crosshair.lineWidth = 30
crosshair.move(to: NSPoint(x: 512, y: 230))
crosshair.line(to: NSPoint(x: 512, y: 794))
crosshair.move(to: NSPoint(x: 230, y: 512))
crosshair.line(to: NSPoint(x: 794, y: 512))
NSColor.white.withAlphaComponent(0.88).setStroke()
crosshair.stroke()

let ring = NSBezierPath(ovalIn: NSRect(x: 314, y: 314, width: 396, height: 396))
ring.lineWidth = 30
NSColor.white.withAlphaComponent(0.92).setStroke()
ring.stroke()

let cursor = NSBezierPath()
cursor.move(to: NSPoint(x: 376, y: 716))
cursor.line(to: NSPoint(x: 690, y: 418))
cursor.line(to: NSPoint(x: 548, y: 392))
cursor.line(to: NSPoint(x: 620, y: 230))
cursor.line(to: NSPoint(x: 542, y: 196))
cursor.line(to: NSPoint(x: 472, y: 356))
cursor.line(to: NSPoint(x: 376, y: 252))
cursor.close()

NSColor.black.withAlphaComponent(0.28).setFill()
var shadowTransform = AffineTransform(translationByX: 20, byY: -22)
let shadowCursor = cursor.copy() as! NSBezierPath
shadowCursor.transform(using: shadowTransform)
shadowCursor.fill()

NSColor.white.setFill()
cursor.fill()
NSColor(calibratedRed: 0.03, green: 0.16, blue: 0.30, alpha: 0.22).setStroke()
cursor.lineWidth = 8
cursor.stroke()

let clickDot = NSBezierPath(ovalIn: NSRect(x: 474, y: 474, width: 76, height: 76))
NSColor(calibratedRed: 1.0, green: 0.83, blue: 0.18, alpha: 1.0).setFill()
clickDot.fill()

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiff),
      let png = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("Could not render icon PNG")
}

try png.write(to: icon1024)

let variants: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (name, outputSize) in variants {
    let resized = NSImage(size: NSSize(width: outputSize, height: outputSize))
    resized.lockFocus()
    image.draw(
        in: NSRect(x: 0, y: 0, width: outputSize, height: outputSize),
        from: rect,
        operation: .sourceOver,
        fraction: 1.0
    )
    resized.unlockFocus()

    guard let resizedTiff = resized.tiffRepresentation,
          let resizedBitmap = NSBitmapImageRep(data: resizedTiff),
          let resizedPng = resizedBitmap.representation(using: .png, properties: [:]) else {
        fatalError("Could not render \(name)")
    }

    try resizedPng.write(to: iconset.appendingPathComponent(name))
}

