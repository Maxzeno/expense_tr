import AppKit
import Foundation

let fileManager = FileManager.default
let brandingDir = URL(fileURLWithPath: fileManager.currentDirectoryPath)
    .appendingPathComponent("assets/branding", isDirectory: true)

try fileManager.createDirectory(at: brandingDir, withIntermediateDirectories: true)

let canvasSize = CGSize(width: 1024, height: 1024)

func roundedRectPath(_ rect: CGRect, radius: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
}

func drawBackgroundLogo() -> NSImage {
    let image = NSImage(size: canvasSize)
    image.lockFocus()

    NSColor(calibratedRed: 247/255, green: 242/255, blue: 234/255, alpha: 1).setFill()
    NSBezierPath(rect: CGRect(origin: .zero, size: canvasSize)).fill()

    let outerRect = CGRect(x: 96, y: 96, width: 832, height: 832)
    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 11/255, green: 110/255, blue: 110/255, alpha: 1),
        NSColor(calibratedRed: 46/255, green: 170/255, blue: 163/255, alpha: 1),
        NSColor(calibratedRed: 240/255, green: 179/255, blue: 90/255, alpha: 1),
    ])!
    gradient.draw(in: roundedRectPath(outerRect, radius: 240), angle: -35)

    let overlayRect = CGRect(x: 160, y: 160, width: 704, height: 704)
    NSColor(calibratedRed: 255/255, green: 255/255, blue: 255/255, alpha: 0.14).setFill()
    roundedRectPath(overlayRect, radius: 210).fill()

    let cardRect = CGRect(x: 300, y: 250, width: 424, height: 534)
    NSColor.white.setStroke()
    let cardPath = roundedRectPath(cardRect, radius: 110)
    cardPath.lineWidth = 34
    cardPath.stroke()

    let handleRect = CGRect(x: 392, y: 196, width: 240, height: 84)
    NSColor(calibratedRed: 247/255, green: 242/255, blue: 234/255, alpha: 1).setFill()
    NSBezierPath(rect: handleRect).fill()

    let receiptRect = CGRect(x: 370, y: 360, width: 284, height: 240)
    let receiptPath = roundedRectPath(receiptRect, radius: 34)
    NSColor(calibratedRed: 247/255, green: 242/255, blue: 234/255, alpha: 1).setFill()
    receiptPath.fill()

    NSColor(calibratedRed: 11/255, green: 110/255, blue: 110/255, alpha: 1).setStroke()
    for (index, length) in [170.0, 170.0, 114.0].enumerated() {
        let y = CGFloat(430 + (index * 60))
        let path = NSBezierPath()
        path.lineWidth = 18
        path.move(to: CGPoint(x: 426, y: y))
        path.line(to: CGPoint(x: 426 + length, y: y))
        path.stroke()
    }

    let coinRect = CGRect(x: 600, y: 620, width: 160, height: 160)
    NSColor(calibratedRed: 240/255, green: 179/255, blue: 90/255, alpha: 1).setFill()
    NSBezierPath(ovalIn: coinRect).fill()

    NSColor(calibratedRed: 20/255, green: 32/255, blue: 51/255, alpha: 1).setStroke()
    let tick = NSBezierPath()
    tick.lineWidth = 20
    tick.lineCapStyle = .round
    tick.move(to: CGPoint(x: 646, y: 706))
    tick.line(to: CGPoint(x: 686, y: 746))
    tick.line(to: CGPoint(x: 730, y: 662))
    tick.stroke()

    image.unlockFocus()
    return image
}

func drawForegroundLogo() -> NSImage {
    let image = NSImage(size: canvasSize)
    image.lockFocus()

    let cardRect = CGRect(x: 300, y: 250, width: 424, height: 534)
    NSColor.white.setStroke()
    let cardPath = roundedRectPath(cardRect, radius: 110)
    cardPath.lineWidth = 34
    cardPath.stroke()

    let handleRect = CGRect(x: 392, y: 196, width: 240, height: 84)
    NSColor.white.setFill()
    NSBezierPath(rect: handleRect).fill()

    let receiptRect = CGRect(x: 370, y: 360, width: 284, height: 240)
    let receiptPath = roundedRectPath(receiptRect, radius: 34)
    NSColor.white.setFill()
    receiptPath.fill()

    NSColor(calibratedRed: 11/255, green: 110/255, blue: 110/255, alpha: 1).setStroke()
    for (index, length) in [170.0, 170.0, 114.0].enumerated() {
        let y = CGFloat(430 + (index * 60))
        let path = NSBezierPath()
        path.lineWidth = 18
        path.move(to: CGPoint(x: 426, y: y))
        path.line(to: CGPoint(x: 426 + length, y: y))
        path.stroke()
    }

    let coinRect = CGRect(x: 600, y: 620, width: 160, height: 160)
    NSColor(calibratedRed: 240/255, green: 179/255, blue: 90/255, alpha: 1).setFill()
    NSBezierPath(ovalIn: coinRect).fill()

    NSColor(calibratedRed: 20/255, green: 32/255, blue: 51/255, alpha: 1).setStroke()
    let tick = NSBezierPath()
    tick.lineWidth = 20
    tick.lineCapStyle = .round
    tick.move(to: CGPoint(x: 646, y: 706))
    tick.line(to: CGPoint(x: 686, y: 746))
    tick.line(to: CGPoint(x: 730, y: 662))
    tick.stroke()

    image.unlockFocus()
    return image
}

func writePNG(_ image: NSImage, to url: URL) throws {
    guard
        let tiffData = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiffData),
        let pngData = bitmap.representation(using: .png, properties: [:])
    else {
        throw NSError(domain: "BrandingGeneration", code: 1)
    }

    try pngData.write(to: url)
}

try writePNG(drawBackgroundLogo(), to: brandingDir.appendingPathComponent("app_logo.png"))
try writePNG(drawForegroundLogo(), to: brandingDir.appendingPathComponent("app_logo_foreground.png"))
