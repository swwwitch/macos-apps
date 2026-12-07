import AppKit
// Mustard base shared with the other apps (same as MenuDiff). Motif: a shelf of skill cards with a sparkle (AI).
let root = URL(fileURLWithPath: CommandLine.arguments[1])
let image = NSImage(size: NSSize(width: 1024, height: 1024))
image.lockFocus()
let box = NSBezierPath(roundedRect: NSRect(x: 80, y: 80, width: 864, height: 864), xRadius: 220, yRadius: 220)
let shadow = NSShadow(); shadow.shadowColor = NSColor.black.withAlphaComponent(0.23); shadow.shadowBlurRadius = 18; shadow.shadowOffset = NSSize(width: 0, height: -7)
NSGraphicsContext.saveGraphicsState(); shadow.set()
NSGradient(starting: NSColor(srgbRed: 1, green: 0.84, blue: 0.19, alpha: 1), ending: NSColor(srgbRed: 0.93, green: 0.69, blue: 0.055, alpha: 1))!.draw(in: box, angle: -75)
NSGraphicsContext.restoreGraphicsState()
NSColor.white.withAlphaComponent(0.35).setStroke(); box.lineWidth = 5; box.stroke()
let brown = NSColor(srgbRed: 0.38, green: 0.27, blue: 0.09, alpha: 1)
let cream = NSColor(srgbRed: 1, green: 0.985, blue: 0.95, alpha: 1)
// Books standing on the shelf.
func book(_ rect: NSRect, filled: Bool) {
    let p = NSBezierPath(roundedRect: rect, xRadius: 22, yRadius: 22)
    NSGraphicsContext.saveGraphicsState()
    let s = NSShadow(); s.shadowColor = NSColor.black.withAlphaComponent(0.18); s.shadowBlurRadius = 12; s.shadowOffset = NSSize(width: 0, height: -5); s.set()
    (filled ? brown : cream).setFill(); p.fill()
    NSGraphicsContext.restoreGraphicsState()
    brown.setStroke(); p.lineWidth = 18; p.stroke()
    (filled ? cream : brown).setFill()
    NSBezierPath(roundedRect: NSRect(x: rect.minX + 28, y: rect.maxY - 110, width: rect.width - 56, height: 22), xRadius: 11, yRadius: 11).fill()
    NSBezierPath(roundedRect: NSRect(x: rect.minX + 28, y: rect.maxY - 160, width: rect.width - 76, height: 22), xRadius: 11, yRadius: 11).fill()
}
book(NSRect(x: 220, y: 300, width: 150, height: 380), filled: false)
book(NSRect(x: 400, y: 300, width: 150, height: 440), filled: true)
book(NSRect(x: 580, y: 300, width: 150, height: 340), filled: false)
// Shelf board.
brown.setFill()
NSBezierPath(roundedRect: NSRect(x: 180, y: 236, width: 664, height: 56), xRadius: 22, yRadius: 22).fill()
// Sparkle (four-pointed star) above the right book.
func sparkle(center c: NSPoint, radius r: CGFloat) {
    let p = NSBezierPath()
    let k: CGFloat = 0.22
    p.move(to: NSPoint(x: c.x, y: c.y + r))
    p.curve(to: NSPoint(x: c.x + r, y: c.y), controlPoint1: NSPoint(x: c.x + r * k, y: c.y + r * k), controlPoint2: NSPoint(x: c.x + r * k, y: c.y + r * k))
    p.curve(to: NSPoint(x: c.x, y: c.y - r), controlPoint1: NSPoint(x: c.x + r * k, y: c.y - r * k), controlPoint2: NSPoint(x: c.x + r * k, y: c.y - r * k))
    p.curve(to: NSPoint(x: c.x - r, y: c.y), controlPoint1: NSPoint(x: c.x - r * k, y: c.y - r * k), controlPoint2: NSPoint(x: c.x - r * k, y: c.y - r * k))
    p.curve(to: NSPoint(x: c.x, y: c.y + r), controlPoint1: NSPoint(x: c.x - r * k, y: c.y + r * k), controlPoint2: NSPoint(x: c.x - r * k, y: c.y + r * k))
    p.close()
    brown.setFill(); p.fill()
}
sparkle(center: NSPoint(x: 700, y: 790), radius: 84)
sparkle(center: NSPoint(x: 806, y: 680), radius: 42)
image.unlockFocus()
let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
try rep.representation(using: .png, properties: [:])!.write(to: root.appendingPathComponent("SkillShelf.png"))
