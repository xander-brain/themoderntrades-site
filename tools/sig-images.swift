// Draws the TMT email signature images (PNG, since Gmail can't show SVG).
// Usage: swift sig-images.swift <out-folder>
import AppKit

let out = CommandLine.arguments[1]
let navy = NSColor(red: 0x0f/255, green: 0x1d/255, blue: 0x33/255, alpha: 1)
let amber = NSColor(red: 0xf2/255, green: 0xa0/255, blue: 0x3d/255, alpha: 1)
let slate = NSColor(red: 0x5b/255, green: 0x6b/255, blue: 0x80/255, alpha: 1)

func font(_ size: CGFloat, _ names: [String], _ weight: NSFont.Weight) -> NSFont {
    for n in names { if let f = NSFont(name: n, size: size) { return f } }
    return NSFont.systemFont(ofSize: size, weight: weight)
}

// Hex mark from tmt-hex.svg (240x240 box, y down), drawn at scale s with origin o.
func drawHex(_ o: NSPoint, _ s: CGFloat) {
    func p(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: o.x + x * s, y: o.y + y * s) }
    func poly(_ pts: [(CGFloat, CGFloat)]) -> NSBezierPath {
        let b = NSBezierPath(); b.move(to: p(pts[0].0, pts[0].1))
        for q in pts.dropFirst() { b.line(to: p(q.0, q.1)) }
        b.close(); return b
    }
    let hex = poly([(120,14),(212,67),(212,173),(120,226),(28,173),(28,67)])
    navy.setFill(); hex.fill()
    amber.setStroke(); hex.lineWidth = 10 * s; hex.lineJoinStyle = .miter; hex.stroke()
    NSColor.white.setFill()
    for r in [(50,86,46,16),(65,86,16,70),(144,86,46,16),(159,86,16,70)] as [(CGFloat,CGFloat,CGFloat,CGFloat)] {
        NSBezierPath(rect: NSRect(x: o.x + r.0 * s, y: o.y + r.1 * s, width: r.2 * s, height: r.3 * s)).fill()
    }
    amber.setFill()
    poly([(100,156),(100,86),(115,86),(120,98),(125,86),(140,86),(140,156),(126,156),(126,118),(120,132),(114,118),(114,156)]).fill()
    NSBezierPath(roundedRect: NSRect(x: o.x + 66 * s, y: o.y + 170 * s, width: 108 * s, height: 8 * s), xRadius: 4 * s, yRadius: 4 * s).fill()
}

func save(_ w: Int, _ h: Int, _ name: String, _ draw: @escaping () -> Void) {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: w, height: h)
    NSGraphicsContext.saveGraphicsState()
    let ctx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = ctx
    // flip so y goes down, like the SVG
    let t = NSAffineTransform(); t.translateX(by: 0, yBy: CGFloat(h)); t.scaleX(by: 1, yBy: -1); t.concat()
    draw()
    NSGraphicsContext.restoreGraphicsState()
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out + "/" + name))
}

func text(_ s: String, _ f: NSFont, _ c: NSColor, _ kern: CGFloat, at pt: NSPoint) {
    let a = NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: c, .kern: kern])
    NSGraphicsContext.saveGraphicsState()
    // undo the flip locally so text isn't upside down
    let h = a.size().height
    let t = NSAffineTransform(); t.translateX(by: pt.x, yBy: pt.y + h); t.scaleX(by: 1, yBy: -1); t.concat()
    a.draw(at: .zero)
    NSGraphicsContext.restoreGraphicsState()
}

// Signature logo: 1200x240 (shown at 600x120), white background.
save(1200, 240, "TMT signature logo 1200x240.png") {
    NSColor.white.setFill(); NSBezierPath(rect: NSRect(x: 0, y: 0, width: 1200, height: 240)).fill()
    drawHex(NSPoint(x: 0, y: 0), 1.0)
    let heavy = font(84, ["Montserrat-Black", "AvenirNext-Heavy"], .black)
    let bold = font(30, ["Montserrat-Bold", "AvenirNext-Bold"], .bold)
    let med = font(28, ["Montserrat-Medium", "AvenirNext-Medium"], .medium)
    text("THE MODERN", bold, slate, 9, at: NSPoint(x: 246, y: 30))
    text("TRADES", heavy, navy, 3, at: NSPoint(x: 240, y: 62))
    amber.setFill(); NSBezierPath(rect: NSRect(x: 248, y: 172, width: 64, height: 5)).fill()
    text("a Poelpro Ventures company", med, slate, 1, at: NSPoint(x: 326, y: 156))
}

// LinkedIn icon, 96x96, to match the other 24 px signature icons.
save(96, 96, "TMT signature icon - LinkedIn.png") {
    NSColor(red: 0x0a/255, green: 0x66/255, blue: 0xc2/255, alpha: 1).setFill()
    NSBezierPath(roundedRect: NSRect(x: 0, y: 0, width: 96, height: 96), xRadius: 18, yRadius: 18).fill()
    text("in", font(62, ["HelveticaNeue-Bold"], .bold), .white, -1, at: NSPoint(x: 20, y: 8))
}
print("ok")
