import AppKit

// Renders known text at known places, runs the screen-search recognizer on it as if it were a 1440×900 screen
// at (100, 50), and checks that each query is found inside the rectangle where it was drawn.
func draw(_ text: String, at p: CGPoint, size: CGFloat, vertical: Bool = false, in ctx: CGContext) -> CGRect {
    let font = NSFont(name: "HiraginoSans-W3", size: size) ?? .systemFont(ofSize: size)
    var rect = CGRect.zero
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    if vertical {
        var y = p.y
        for ch in text { let s = NSAttributedString(string: String(ch), attributes: [.font: font]); s.draw(at: CGPoint(x: p.x, y: y)); y -= size * 1.1 }
        rect = CGRect(x: p.x, y: y + size * 1.1, width: size * 1.1, height: p.y - y + size * 0.1)
    } else {
        let s = NSAttributedString(string: text, attributes: [.font: font])
        s.draw(at: p); rect = CGRect(origin: p, size: s.size())
    }
    NSGraphicsContext.restoreGraphicsState()
    return rect
}

let scale: CGFloat = 2, w: CGFloat = 1440, h: CGFloat = 900
let ctx = CGContext(data: nil, width: Int(w * scale), height: Int(h * scale), bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.scaleBy(x: scale, y: scale)
ctx.setFillColor(.white); ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
// A "picture": grey box with white text, like text inside a screenshot or video frame.
ctx.setFillColor(CGColor(gray: 0.25, alpha: 1)); ctx.fill(CGRect(x: 700, y: 300, width: 600, height: 200))
var expected: [(String, CGRect)] = []
expected.append(("A-1023", draw("請求書番号 A-1023 を確認", at: CGPoint(x: 80, y: 760), size: 28, in: ctx)))
expected.append(("デザイン", draw("デザインの学びを仕事の力に", at: CGPoint(x: 80, y: 600), size: 32, in: ctx)))
ctx.setFillColor(.white)
let attrsWhite = { (t: String, p: CGPoint) -> CGRect in
    NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    let s = NSAttributedString(string: t, attributes: [.font: NSFont.boldSystemFont(ofSize: 40), .foregroundColor: NSColor.white]); s.draw(at: p)
    NSGraphicsContext.restoreGraphicsState(); return CGRect(origin: p, size: s.size()) }
expected.append(("bitmap", attrsWhite("Search bitmap text", CGPoint(x: 740, y: 380))))
expected.append(("縦組み", draw("縦組みの見出し", at: CGPoint(x: 300, y: 420), size: 36, vertical: true, in: ctx)))
let image = ctx.makeImage()!
try? NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "/dev/null"))

let frame = CGRect(x: 100, y: 50, width: w, height: h)
let sem = DispatchSemaphore(value: 0)
var failures = 0
Task {
    let lines = try await ScreenReader.recognize(.init(frame: frame, image: image))
    for l in lines { print("LINE", l.text, l.lineBox.integral) }
    for (query, drawn) in expected {
        let target = drawn.offsetBy(dx: frame.minX, dy: frame.minY).insetBy(dx: -12, dy: -12)
        let hits = lines.flatMap { line in ScreenMatch.ranges(of: query, in: line.text).map { line.box($0) ?? line.lineBox } }
        let ok = hits.count == 1 && target.contains(hits[0])
        if !ok { failures += 1 }
        print(ok ? "OK  " : "FAIL", query, "hits:", hits.map { $0.integral }, "drawn:", target.integral)
    }
    sem.signal()
}
sem.wait()
if failures > 0 { print("FAIL: \(failures) queries"); exit(1) }
print("PASS: screen search finds text (incl. inside a picture and vertical Japanese) at the drawn place")
