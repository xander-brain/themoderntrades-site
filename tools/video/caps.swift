import AppKit
func png(_ path: String, _ draw: () -> Void) {
  let img = NSImage(size: NSSize(width: 1080, height: 1920))
  img.lockFocus(); NSColor.clear.set(); NSRect(x:0,y:0,width:1080,height:1920).fill(); draw(); img.unlockFocus()
  let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
  try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
func caption(_ text: String, y: CGFloat, size: CGFloat = 64) {
  let p = NSMutableParagraphStyle(); p.alignment = .center
  let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: size, weight: .heavy), .foregroundColor: NSColor.white, .paragraphStyle: p]
  let s = NSAttributedString(string: text, attributes: attrs)
  let r = s.boundingRect(with: NSSize(width: 940, height: 600), options: [.usesLineFragmentOrigin])
  let box = NSRect(x: (1080 - r.width)/2 - 36, y: y - 24, width: r.width + 72, height: r.height + 48)
  NSColor(calibratedRed: 0.06, green: 0.12, blue: 0.22, alpha: 0.88).setFill()
  NSBezierPath(roundedRect: box, xRadius: 28, yRadius: 28).fill()
  NSColor(calibratedRed: 0.878, green: 0.541, blue: 0.173, alpha: 1).setFill()
  NSRect(x: box.minX, y: box.minY, width: box.width, height: 8).fill()
  s.draw(with: NSRect(x: (1080 - r.width)/2, y: y, width: r.width, height: r.height), options: [.usesLineFragmentOrigin])
}
let out = CommandLine.arguments[1]
let caps = ["a": "Lawn guys: watch this", "b": "1. Talk to your phone at the curb", "c": "2. Logged and priced. No notebook.", "d": "3. Every customer's invoice, done"]
for (k, t) in caps { png("\(out)/cap_\(k).png") { caption(t, y: 300) } }
// end card
let logo = NSImage(contentsOfFile: CommandLine.arguments[2])!
png("\(out)/end.png") {
  NSColor(calibratedRed: 0.06, green: 0.12, blue: 0.22, alpha: 1).setFill(); NSRect(x:0,y:0,width:1080,height:1920).fill()
  logo.draw(in: NSRect(x: 240, y: 960, width: 600, height: 600))
  let p = NSMutableParagraphStyle(); p.alignment = .center; p.lineSpacing = 12
  func line(_ t: String, _ y: CGFloat, _ sz: CGFloat, _ c: NSColor, _ w: NSFont.Weight) {
    NSAttributedString(string: t, attributes: [.font: NSFont.systemFont(ofSize: sz, weight: w), .foregroundColor: c, .paragraphStyle: p]).draw(in: NSRect(x: 60, y: y, width: 960, height: sz*1.5))
  }
  let amber = NSColor(calibratedRed: 0.878, green: 0.541, blue: 0.173, alpha: 1)
  line("Get paid right. Get your evenings back.", 820, 50, .white, .bold)
  line("Book a free call", 640, 64, amber, .heavy)
  line("themoderntrades.com", 540, 56, .white, .semibold)
  line("(321) 321-3820", 450, 56, .white, .semibold)
}
