import AppKit
// Mustard base shared with the other apps (same as SkillShelf). Motif: a strip at the top of a screen with a sun and a calendar.
let root = URL(fileURLWithPath: CommandLine.arguments[1])
let image = NSImage(size: NSSize(width: 1024, height: 1024))
image.lockFocus()
let box = NSBezierPath(roundedRect: NSRect(x: 80, y: 80, width: 864, height: 864), xRadius: 220, yRadius: 220)
let shadow = NSShadow(); shadow.shadowColor = NSColor.black.withAlphaComponent(0.23); shadow.shadowBlurRadius = 18; shadow.shadowOffset = NSSize(width: 0, height: -7)
NSGraphicsContext.saveGraphicsState(); shadow.set()
let mustard = NSGradient(starting: NSColor(srgbRed: 1, green: 0.84, blue: 0.19, alpha: 1), ending: NSColor(srgbRed: 0.93, green: 0.69, blue: 0.055, alpha: 1))!
mustard.draw(in: box, angle: -75)
NSGraphicsContext.restoreGraphicsState()
NSColor.white.withAlphaComponent(0.35).setStroke(); box.lineWidth = 5; box.stroke()
let brown = NSColor(srgbRed: 0.38, green: 0.27, blue: 0.09, alpha: 1)
let cream = NSColor(srgbRed: 1, green: 0.985, blue: 0.95, alpha: 1)
func rounded(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> NSBezierPath { NSBezierPath(roundedRect: NSRect(x: x, y: y, width: w, height: h), xRadius: r, yRadius: r) }
func shadowed(_ draw: () -> Void) {
    NSGraphicsContext.saveGraphicsState()
    let s = NSShadow(); s.shadowColor = NSColor.black.withAlphaComponent(0.18); s.shadowBlurRadius = 12; s.shadowOffset = NSSize(width: 0, height: -5); s.set()
    draw()
    NSGraphicsContext.restoreGraphicsState()
}
// A strip hanging from the top edge of a screen, with the sun behind a calendar page.
let screen = rounded(212, 262, 600, 500, 64)
shadowed { cream.setFill(); screen.fill() }
NSGraphicsContext.saveGraphicsState(); screen.addClip()
brown.setFill(); rounded(312, 560, 400, 260, 56).fill()
NSGraphicsContext.restoreGraphicsState()
brown.setStroke(); screen.lineWidth = 28; screen.stroke()
let yellow = NSColor(srgbRed: 1, green: 0.8, blue: 0.2, alpha: 1)
yellow.setFill(); NSBezierPath(ovalIn: NSRect(x: 364, y: 612, width: 92, height: 92)).fill()
cream.setFill(); for i in 0..<2 { rounded(500, 672 - CGFloat(i) * 60, i == 0 ? 160 : 110, 30, 15).fill() }
brown.setFill()
for row in 0..<2 { for column in 0..<4 {
    (row == 1 && column == 1 ? NSColor(srgbRed: 0.93, green: 0.6, blue: 0.05, alpha: 1) : brown).setFill()
    rounded(304 + CGFloat(column) * 112, 446 - CGFloat(row) * 104, 80, 68, 20).fill()
} }
image.unlockFocus()
let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
try rep.representation(using: .png, properties: [:])!.write(to: root.appendingPathComponent("DayStrip.png"))
