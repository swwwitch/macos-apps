import AppKit
// Mustard base shared with the other apps (same as SkillShelf). Motif: an external drive with its file list, and a magnifying glass.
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
// The external drive: an upright slab with the file list on it and a lamp at the bottom.
let drive = rounded(246, 212, 420, 600, 64)
shadowed { cream.setFill(); drive.fill() }
NSGraphicsContext.saveGraphicsState(); drive.addClip()
brown.setFill(); NSBezierPath(rect: NSRect(x: 246, y: 212, width: 420, height: 132)).fill()
NSGraphicsContext.restoreGraphicsState()
brown.setStroke(); drive.lineWidth = 24; drive.stroke()
cream.setFill(); NSBezierPath(ovalIn: NSRect(x: 310, y: 262, width: 40, height: 40)).fill()
brown.setFill()
for (y, width) in [(706, 230), (626, 190), (546, 130), (466, 90)] as [(CGFloat, CGFloat)] {
    rounded(310, y, 34, 34, 17).fill()
    rounded(370, y + 2, width, 30, 15).fill()
}
// The magnifying glass over its lower right.
let center = NSPoint(x: 648, y: 440), radius: CGFloat = 138
let handle = NSBezierPath()
handle.move(to: NSPoint(x: center.x + radius * 0.78, y: center.y - radius * 0.78)); handle.line(to: NSPoint(x: 838, y: 250))
handle.lineCapStyle = .round
cream.setStroke(); handle.lineWidth = 104; handle.stroke()
let halo = NSBezierPath(ovalIn: NSRect(x: center.x - radius - 44, y: center.y - radius - 44, width: (radius + 44) * 2, height: (radius + 44) * 2))
cream.setFill(); halo.fill()
brown.setStroke(); handle.lineWidth = 64; handle.stroke()
let lens = NSBezierPath(ovalIn: NSRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
mustard.draw(in: lens, angle: -75)
lens.lineWidth = 44; lens.stroke()
image.unlockFocus()
let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
try rep.representation(using: .png, properties: [:])!.write(to: root.appendingPathComponent("DriveLedger.png"))
