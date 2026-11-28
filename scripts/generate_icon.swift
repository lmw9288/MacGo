import AppKit
import Foundation

let size: CGFloat = 1024
let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: Int(size),
    pixelsHigh: Int(size),
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
)!

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

let rect = CGRect(x: 0, y: 0, width: size, height: size)
let corner: CGFloat = 220
let bgPath = NSBezierPath(roundedRect: rect.insetBy(dx: 24, dy: 24), xRadius: corner, yRadius: corner)

// Rich warm Kaya-wood background gradient
let woodGradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.90, green: 0.75, blue: 0.50, alpha: 1.0),
    NSColor(calibratedRed: 0.80, green: 0.62, blue: 0.36, alpha: 1.0),
    NSColor(calibratedRed: 0.73, green: 0.54, blue: 0.29, alpha: 1.0)
])!
woodGradient.draw(in: bgPath, angle: -45)

// Subtle inner border
NSColor(calibratedRed: 0.42, green: 0.27, blue: 0.12, alpha: 0.55).setStroke()
bgPath.lineWidth = 14
bgPath.stroke()

// Draw 3x3 intersection grid lines in center
let gridColor = NSColor(calibratedRed: 0.22, green: 0.13, blue: 0.05, alpha: 0.85)
gridColor.setStroke()
let positions: [CGFloat] = [312, 512, 712]
for pos in positions {
    let h = NSBezierPath()
    h.move(to: CGPoint(x: 160, y: pos))
    h.line(to: CGPoint(x: 864, y: pos))
    h.lineWidth = 10
    h.stroke()

    let v = NSBezierPath()
    v.move(to: CGPoint(x: pos, y: 160))
    v.line(to: CGPoint(x: pos, y: 864))
    v.lineWidth = 10
    v.stroke()
}

// Star point at center (512, 512)
let hoshi = NSBezierPath(ovalIn: CGRect(x: 512 - 18, y: 512 - 18, width: 36, height: 36))
gridColor.setFill()
hoshi.fill()

func drawStone(center: CGPoint, radius: CGFloat, isBlack: Bool) {
    let stoneRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    let shadowRect = stoneRect.offsetBy(dx: 12, dy: -16)
    NSColor(calibratedWhite: 0, alpha: 0.34).setFill()
    NSBezierPath(ovalIn: shadowRect).fill()

    let path = NSBezierPath(ovalIn: stoneRect)
    if isBlack {
        let grad = NSGradient(colors: [
            NSColor(calibratedWhite: 0.38, alpha: 1.0),
            NSColor(calibratedWhite: 0.12, alpha: 1.0),
            NSColor(calibratedWhite: 0.03, alpha: 1.0)
        ])!
        grad.draw(in: path, relativeCenterPosition: NSPoint(x: -0.35, y: 0.35))
    } else {
        let grad = NSGradient(colors: [
            NSColor(calibratedWhite: 1.0, alpha: 1.0),
            NSColor(calibratedWhite: 0.93, alpha: 1.0),
            NSColor(calibratedWhite: 0.78, alpha: 1.0)
        ])!
        grad.draw(in: path, relativeCenterPosition: NSPoint(x: -0.32, y: 0.32))
        NSColor(calibratedWhite: 0.0, alpha: 0.18).setStroke()
        path.lineWidth = 4
        path.stroke()
    }
}

// Classic diagonal pair of Black & White stones
drawStone(center: CGPoint(x: 312, y: 712), radius: 112, isBlack: true)
drawStone(center: CGPoint(x: 712, y: 712), radius: 112, isBlack: false)
drawStone(center: CGPoint(x: 712, y: 312), radius: 112, isBlack: true)
drawStone(center: CGPoint(x: 312, y: 312), radius: 112, isBlack: false)

NSGraphicsContext.restoreGraphicsState()

let outPath = CommandLine.arguments[1]
let baseImage = NSImage(size: NSSize(width: size, height: size))
baseImage.addRepresentation(rep)

func pngData(for image: NSImage, pixelSize: Int) -> Data {
    let targetRep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: targetRep)
    image.draw(in: NSRect(x: 0, y: 0, width: pixelSize, height: pixelSize))
    NSGraphicsContext.restoreGraphicsState()
    return targetRep.representation(using: .png, properties: [:])!
}

if outPath.hasSuffix(".icns") {
    let entries: [(String, Int)] = [
        ("ic10", 1024),
        ("ic09", 512),
        ("ic08", 256),
        ("ic07", 128),
        ("ic12", 64),
        ("ic11", 32),
        ("icp4", 16)
    ]
    var body = Data()
    for (type, px) in entries {
        let png = pngData(for: baseImage, pixelSize: px)
        let chunkLen = UInt32(8 + png.count).bigEndian
        body.append(contentsOf: type.utf8)
        withUnsafeBytes(of: chunkLen) { body.append(contentsOf: $0) }
        body.append(png)
    }
    var icns = Data("icns".utf8)
    let totalLen = UInt32(8 + body.count).bigEndian
    withUnsafeBytes(of: totalLen) { icns.append(contentsOf: $0) }
    icns.append(body)
    try icns.write(to: URL(fileURLWithPath: outPath))
} else {
    let png = rep.representation(using: .png, properties: [:])!
    try png.write(to: URL(fileURLWithPath: outPath))
}
