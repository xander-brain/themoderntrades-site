// Draws TMT social images: square profile picture, Facebook cover and LinkedIn cover.
// Usage: swift social-images.swift <out-folder>
import AppKit
let out = CommandLine.arguments[1]
let navy = NSColor(red: 0x0f/255, green: 0x1d/255, blue: 0x33/255, alpha: 1)
let amber = NSColor(red: 0xf2/255, green: 0xa0/255, blue: 0x3d/255, alpha: 1)
func drawHex(_ o: NSPoint, _ s: CGFloat) {
    func p(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: o.x + x * s, y: o.y + y * s) }
    func poly(_ pts: [(CGFloat, CGFloat)]) -> NSBezierPath { let b = NSBezierPath(); b.move(to: p(pts[0].0, pts[0].1)); for q in pts.dropFirst() { b.line(to: p(q.0, q.1)) }; b.close(); return b }
    let hex = poly([(120,14),(212,67),(212,173),(120,226),(28,173),(28,67)])
    navy.setFill(); hex.fill(); amber.setStroke(); hex.lineWidth = 10 * s; hex.stroke()
    NSColor.white.setFill()
    for r in [(50,86,46,16),(65,86,16,70),(144,86,46,16),(159,86,16,70)] as [(CGFloat,CGFloat,CGFloat,CGFloat)] { NSBezierPath(rect: NSRect(x: o.x + r.0 * s, y: o.y + r.1 * s, width: r.2 * s, height: r.3 * s)).fill() }
    amber.setFill()
    poly([(100,156),(100,86),(115,86),(120,98),(125,86),(140,86),(140,156),(126,156),(126,118),(120,132),(114,118),(114,156)]).fill()
    NSBezierPath(roundedRect: NSRect(x: o.x + 66 * s, y: o.y + 170 * s, width: 108 * s, height: 8 * s), xRadius: 4 * s, yRadius: 4 * s).fill()
}
func font(_ size: CGFloat, _ names: [String], _ w: NSFont.Weight) -> NSFont { for n in names { if let f = NSFont(name: n, size: size) { return f } }; return NSFont.systemFont(ofSize: size, weight: w) }
func text(_ s: String, _ f: NSFont, _ c: NSColor, _ kern: CGFloat, at pt: NSPoint) {
    let a = NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: c, .kern: kern])
    NSGraphicsContext.saveGraphicsState(); let h = a.size().height
    let t = NSAffineTransform(); t.translateX(by: pt.x, yBy: pt.y + h); t.scaleX(by: 1, yBy: -1); t.concat(); a.draw(at: .zero); NSGraphicsContext.restoreGraphicsState()
}
func save(_ w: Int, _ h: Int, _ name: String, _ draw: () -> Void) {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: w, height: h); NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let t = NSAffineTransform(); t.translateX(by: 0, yBy: CGFloat(h)); t.scaleX(by: 1, yBy: -1); t.concat(); draw(); NSGraphicsContext.restoreGraphicsState()
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out + "/" + name))
}
// Profile picture 1080x1080: white background, hex centered (profile pictures are cropped to a circle).
save(1080, 1080, "TMT profile picture 1080.png") {
    NSColor.white.setFill(); NSBezierPath(rect: NSRect(x: 0, y: 0, width: 1080, height: 1080)).fill()
    let s: CGFloat = 3.4; drawHex(NSPoint(x: 540 - 120 * s, y: 540 - 120 * s), s)
}
// Facebook cover 1640x624: navy, hex + THE MODERN TRADES + tagline, kept centered for mobile crop.
save(1640, 624, "TMT facebook cover 1640x624.png") {
    navy.setFill(); NSBezierPath(rect: NSRect(x: 0, y: 0, width: 1640, height: 624)).fill()
    amber.setFill(); NSBezierPath(rect: NSRect(x: 0, y: 612, width: 1640, height: 12)).fill()
    let s: CGFloat = 1.45; drawHex(NSPoint(x: 330, y: 312 - 120 * s), s)
    text("THE MODERN", font(40, ["Montserrat-Bold","AvenirNext-Bold"], .bold), NSColor(white: 0.8, alpha: 1), 12, at: NSPoint(x: 700, y: 170))
    text("TRADES", font(120, ["Montserrat-Black","AvenirNext-Heavy"], .black), .white, 4, at: NSPoint(x: 692, y: 215))
    text("Get paid right. Get your evenings back.", font(38, ["Montserrat-Medium","AvenirNext-Medium"], .medium), amber, 0.5, at: NSPoint(x: 700, y: 380))
}
// LinkedIn company cover 1128x191: navy, hex + name + tagline, centered (LinkedIn covers the left with the logo on mobile).
save(1128, 191, "TMT linkedin cover 1128x191.png") {
    navy.setFill(); NSBezierPath(rect: NSRect(x: 0, y: 0, width: 1128, height: 191)).fill()
    amber.setFill(); NSBezierPath(rect: NSRect(x: 0, y: 185, width: 1128, height: 6)).fill()
    let s: CGFloat = 0.62; drawHex(NSPoint(x: 330, y: 95 - 120 * s), s)
    text("THE MODERN", font(16, ["Montserrat-Bold","AvenirNext-Bold"], .bold), NSColor(white: 0.8, alpha: 1), 5, at: NSPoint(x: 500, y: 40))
    text("TRADES", font(50, ["Montserrat-Black","AvenirNext-Heavy"], .black), .white, 2, at: NSPoint(x: 496, y: 58))
    text("Get paid right. Get your evenings back.", font(17, ["Montserrat-Medium","AvenirNext-Medium"], .medium), amber, 0.3, at: NSPoint(x: 500, y: 128))
}
// YouTube banner 2560x1440: everything that matters sits in the centered 1546x423 safe area (phones show only that).
save(2560, 1440, "TMT youtube banner 2560x1440.png") {
    navy.setFill(); NSBezierPath(rect: NSRect(x: 0, y: 0, width: 2560, height: 1440)).fill()
    let s: CGFloat = 1.45; drawHex(NSPoint(x: 740, y: 720 - 120 * s), s)
    text("THE MODERN", font(40, ["Montserrat-Bold","AvenirNext-Bold"], .bold), NSColor(white: 0.8, alpha: 1), 12, at: NSPoint(x: 1110, y: 578))
    text("TRADES", font(120, ["Montserrat-Black","AvenirNext-Heavy"], .black), .white, 4, at: NSPoint(x: 1102, y: 623))
    text("Get paid right. Get your evenings back.", font(38, ["Montserrat-Medium","AvenirNext-Medium"], .medium), amber, 0.5, at: NSPoint(x: 1110, y: 788))
}
print("ok")
