import Cocoa

let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size)
image.lockFocus()

guard let ctx = NSGraphicsContext.current?.cgContext else { exit(1) }

let rect = NSRect(origin: .zero, size: size)
let path = NSBezierPath(roundedRect: rect, xRadius: 220, yRadius: 220)

let colors = [
    NSColor(calibratedRed: 0.1, green: 0.12, blue: 0.15, alpha: 1.0).cgColor,
    NSColor(calibratedRed: 0.05, green: 0.06, blue: 0.08, alpha: 1.0).cgColor
] as CFArray
if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0]) {
    path.addClip()
    ctx.drawLinearGradient(gradient, start: CGPoint(x: size.width/2, y: size.height), end: CGPoint(x: size.width/2, y: 0), options: [])
}

ctx.setStrokeColor(NSColor(calibratedRed: 0.2, green: 0.8, blue: 0.5, alpha: 1.0).cgColor)
ctx.setLineWidth(50)
ctx.setLineCap(.round)
ctx.setLineJoin(.round)

let p = NSBezierPath()
p.move(to: NSPoint(x: 200, y: 300))
p.line(to: NSPoint(x: 400, y: 700))
p.line(to: NSPoint(x: 600, y: 400))
p.line(to: NSPoint(x: 850, y: 800))
p.stroke()

ctx.setFillColor(NSColor(calibratedRed: 0.2, green: 0.8, blue: 0.5, alpha: 1.0).cgColor)
let dots = [
    NSRect(x: 200 - 50, y: 300 - 50, width: 100, height: 100),
    NSRect(x: 400 - 50, y: 700 - 50, width: 100, height: 100),
    NSRect(x: 600 - 50, y: 400 - 50, width: 100, height: 100),
    NSRect(x: 850 - 50, y: 800 - 50, width: 100, height: 100)
]
for dot in dots {
    NSBezierPath(ovalIn: dot).fill()
}

image.unlockFocus()

if let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) {
    try? png.write(to: URL(fileURLWithPath: "icon.png"))
}
