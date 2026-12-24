import Foundation
import CoreGraphics
import ImageIO

// 生成した画像を変換し、macOS（ImageIO）で読み戻して大きさ・色・透明・向き・保存名を確かめる。
// 引数に avifdec のパスがあれば、libavif（厳密な検査）でも開けることを確かめる。
var failures = 0
func check(_ condition: Bool, _ name: String, _ detail: @autoclosure () -> String = "") {
    if condition { print("ok   \(name)") } else { failures += 1; print("FAIL \(name) \(detail())") }
}
let fm = FileManager.default
let base = fm.temporaryDirectory.appendingPathComponent("avifdrop-test-\(UUID().uuidString)")
try fm.createDirectory(at: base, withIntermediateDirectories: true)
let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!, p3 = CGColorSpace(name: CGColorSpace.displayP3)!
/// 左上だけ赤、ほかは青（alpha は青の部分）
func picture(_ w: Int, _ h: Int, _ space: CGColorSpace = sRGB, bits: Int = 8, alpha: CGFloat? = nil) -> CGImage {
    let info: CGImageAlphaInfo = space.model == .rgb ? (alpha == nil ? .noneSkipLast : .premultipliedLast) : .none
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: bits, bytesPerRow: 0, space: space, bitmapInfo: info.rawValue)!
    c.setFillColor(CGColor(srgbRed: 0, green: 0, blue: 1, alpha: alpha ?? 1)); c.fill(CGRect(x: 0, y: 0, width: w, height: h))
    c.setBlendMode(.copy)
    c.setFillColor(CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)); c.fill(CGRect(x: 0, y: h / 2, width: w / 2, height: h - h / 2))
    return c.makeImage()!
}
@discardableResult func save(_ images: [CGImage], _ name: String, _ type: String, _ properties: [CFString: Any] = [:]) -> URL {
    let url = base.appendingPathComponent(name)
    try! fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    let d = CGImageDestinationCreateWithURL(url as CFURL, type as CFString, images.count, nil)!
    images.forEach { CGImageDestinationAddImage(d, $0, properties as CFDictionary) }
    precondition(CGImageDestinationFinalize(d)); return url
}
func pixel(_ image: CGImage, _ fx: Double, _ fy: Double) -> [Int] {   // 左上が原点、sRGB・premultiplied
    var b = [UInt8](repeating: 0, count: image.width * image.height * 4)
    CGContext(data: &b, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4, space: sRGB, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        .draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    let x = min(image.width - 1, Int(Double(image.width) * fx)), y = min(image.height - 1, Int(Double(image.height) * fy)), i = (y * image.width + x) * 4
    return b[i..<i + 4].map(Int.init)
}
func near(_ a: [Int], _ b: [Int], _ tolerance: Int = 12) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= tolerance } }
let decoder = CommandLine.arguments.dropFirst().first
func verify(_ source: URL, _ name: String, size: (Int, Int), red: (Double, Double) = (0.25, 0.25), blue: [Int]? = [0, 0, 255, 255], redValue: [Int] = [255, 0, 0, 255], depth: Int = 8) {
    do {
        let result = try AvifEncoder.convert(source, quality: 80, threads: 4)
        let reader = CGImageSourceCreateWithURL(result.output as CFURL, nil)!, image = CGImageSourceCreateImageAtIndex(reader, 0, nil)!
        check(image.width == size.0 && image.height == size.1, "\(name)：大きさ", "\(image.width)x\(image.height)")
        let r = pixel(image, red.0, red.1), b = pixel(image, 1 - red.0, 1 - red.1)
        check(near(r, redValue) && (blue == nil || near(b, blue!)), "\(name)：色と向き", "\(r) \(b)")
        let properties = CGImageSourceCopyPropertiesAtIndex(reader, 0, nil) as! [CFString: Any]
        check(properties[kCGImagePropertyDepth] as? Int == depth, "\(name)：\(depth)bit", "\(properties)")
        check(properties[kCGImagePropertyGPSDictionary] == nil, "\(name)：位置情報なし")
        if let decoder {
            let p = Process(); p.executableURL = URL(fileURLWithPath: decoder); p.arguments = ["--info", result.output.path]
            let pipe = Pipe(); p.standardOutput = pipe; p.standardError = pipe; try p.run()
            let text = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self); p.waitUntilExit()
            check(p.terminationStatus == 0 && !text.contains("ERROR") && text.contains("YUV444"), "\(name)：libavif で開ける・4:4:4", text)
        }
    } catch { check(false, name, "\(error)") }
}

verify(save([picture(640, 480)], "png.png", "public.png"), "PNG", size: (640, 480))
verify(save([picture(1601, 1001)], "odd.png", "public.png"), "奇数サイズ", size: (1601, 1001))
verify(save([picture(1, 1)], "one.png", "public.png"), "1px", size: (1, 1), red: (0, 0), blue: nil, redValue: [0, 0, 255, 255])
verify(save([picture(1600, 1000, bits: 16, alpha: 0.5)], "deep.png", "public.png"), "16bit・半透明", size: (1600, 1000), blue: [0, 0, 128, 128], depth: 10)
verify(save([picture(801, 601, alpha: 0)], "alpha.png", "public.png"), "透明", size: (801, 601), blue: [0, 0, 0, 0])
verify(save([picture(640, 480, p3)], "p3.png", "public.png"), "Display P3", size: (640, 480))
// 赤（左上）が、向きを反映したあとに来る位置
for (orientation, red) in [(1, (0.25, 0.25)), (2, (0.75, 0.25)), (3, (0.75, 0.75)), (4, (0.25, 0.75)), (5, (0.25, 0.25)), (6, (0.75, 0.25)), (7, (0.75, 0.75)), (8, (0.25, 0.75))] {
    let url = save([picture(400, 300)], "o\(orientation).jpg", "public.jpeg", [kCGImagePropertyOrientation: orientation, kCGImageDestinationLossyCompressionQuality: 1,
        kCGImagePropertyGPSDictionary: [kCGImagePropertyGPSLatitude: 35.0, kCGImagePropertyGPSLatitudeRef: "N"]])
    verify(url, "向き\(orientation)", size: orientation >= 5 ? (300, 400) : (400, 300), red: red)
}
// CMYK・グレーは sRGB に。macOS が元の画像を sRGB に変えた色と比べる
for (name, space) in [("cmyk", CGColorSpace(name: CGColorSpace.genericCMYK)!), ("gray", CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)!)] {
    let image = picture(640, 480, space)
    verify(save([image], name + ".tiff", "public.tiff"), name, size: (640, 480), blue: pixel(image, 0.75, 0.75), redValue: pixel(image, 0.25, 0.25))
}
let gif = try AvifEncoder.convert(save([picture(64, 64), picture(64, 64)], "anim.gif", "com.compuserve.gif"), quality: 65, threads: 2)
check(gif.firstFrameOnly, "GIF は最初の1枚だけと知らせる")

// 保存名・上書きしない・元の画像を変えない
let png = base.appendingPathComponent("png.png"), before = try Data(contentsOf: png), first = try Data(contentsOf: base.appendingPathComponent("png.avif"))
let second = try AvifEncoder.convert(png, quality: 40, threads: 4)
check(second.output.lastPathComponent == "png-2.avif", "同じ名前があれば -2")
check(try Data(contentsOf: base.appendingPathComponent("png.avif")) == first && Data(contentsOf: png) == before, "既存の AVIF と元の画像はそのまま")
check(Int64(second.after) == AvifEncoder.fileSize(second.output) && second.before == Int64(before.count), "容量の表示")
let broken = base.appendingPathComponent("broken.png"); try Data("not an image".utf8).write(to: broken)
check({ do { _ = try AvifEncoder.convert(broken, quality: 65, threads: 2); return false } catch { return error as? ConvertError == .unreadable } }(), "壊れた画像はエラー")
let locked = save([picture(32, 32)], "locked/a.png", "public.png").deletingLastPathComponent()
chmod(locked.path, 0o555)
check({ do { _ = try AvifEncoder.convert(locked.appendingPathComponent("a.png"), quality: 65, threads: 2); return false } catch { if case .write = error as? ConvertError { return true } else { return false } } }(), "書き込めない場所はエラー")
chmod(locked.path, 0o755)

// フォルダーの中を集める
for name in ["f/b.png", "f/a.png", "f/sub/c.png", "f/.hidden.png"] { save([picture(8, 8)], name, "public.png") }
try Data("x".utf8).write(to: base.appendingPathComponent("f/memo.txt")); try first.write(to: base.appendingPathComponent("f/done.avif"))
let folder = base.appendingPathComponent("f")
let found = ImageFinder.collect([folder, folder.appendingPathComponent("a.png"), folder.appendingPathComponent("memo.txt"), folder.appendingPathComponent("done.avif")])
check(found.images.map(\.lastPathComponent) == ["a.png", "b.png", "c.png"] && found.skipped == 2, "フォルダーの中の画像（重複・不可視・AVIF を除く）", "\(found)")
let leftovers = (fm.enumerator(atPath: base.path)?.allObjects as? [String] ?? []).filter { $0.contains(".avifdrop-") }
check(leftovers.isEmpty, "作りかけが残らない", "\(leftovers)")
try? fm.removeItem(at: base)
print(failures == 0 ? "PASS" : "FAILED \(failures)"); exit(failures == 0 ? 0 : 1)
