import AppKit
// Mustard base shared with the other apps (same as SkillShelf). Motif: a picture dropping into a tray.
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
// The picture: a framed landscape.
let card = rounded(272, 420, 480, 400, 56)
shadowed { cream.setFill(); card.fill() }
NSGraphicsContext.saveGraphicsState(); card.addClip()
brown.setFill()
let hills = NSBezierPath()
hills.move(to: NSPoint(x: 272, y: 420)); hills.line(to: NSPoint(x: 272, y: 520)); hills.line(to: NSPoint(x: 412, y: 660)); hills.line(to: NSPoint(x: 520, y: 552))
hills.line(to: NSPoint(x: 590, y: 622)); hills.line(to: NSPoint(x: 752, y: 470)); hills.line(to: NSPoint(x: 752, y: 420)); hills.close(); hills.fill()
NSBezierPath(ovalIn: NSRect(x: 590, y: 676, width: 82, height: 82)).fill()
NSGraphicsContext.restoreGraphicsState()
brown.setStroke(); card.lineWidth = 24; card.stroke()
// The arrow, straddling the lower edge of the picture.
let arrow = NSBezierPath()
arrow.move(to: NSPoint(x: 512, y: 520)); arrow.line(to: NSPoint(x: 512, y: 350))
arrow.move(to: NSPoint(x: 424, y: 424)); arrow.line(to: NSPoint(x: 512, y: 336)); arrow.line(to: NSPoint(x: 600, y: 424))
arrow.lineCapStyle = .round; arrow.lineJoinStyle = .round
cream.setStroke(); arrow.lineWidth = 104; arrow.stroke()
brown.setStroke(); arrow.lineWidth = 52; arrow.stroke()
// The tray it drops into.
let tray = NSBezierPath()
tray.move(to: NSPoint(x: 262, y: 312)); tray.line(to: NSPoint(x: 262, y: 212)); tray.line(to: NSPoint(x: 762, y: 212)); tray.line(to: NSPoint(x: 762, y: 312))
tray.lineCapStyle = .round; tray.lineJoinStyle = .round; tray.lineWidth = 52; tray.stroke()
image.unlockFocus()
let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
try rep.representation(using: .png, properties: [:])!.write(to: root.appendingPathComponent("AvifDrop.png"))
