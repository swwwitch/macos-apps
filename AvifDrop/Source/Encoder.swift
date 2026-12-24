import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }
func LF(_ key: String, _ args: CVarArg...) -> String { String(format: L(key), arguments: args) }

enum ConvertError: LocalizedError, Equatable {
    case unreadable, tooLarge, encode(String), write(String)
    var errorDescription: String? {
        switch self {
        case .unreadable: return L("error.unreadable")
        case .tooLarge: return L("error.tooLarge")
        case .encode(let detail): return LF("error.encode", detail)
        case .write(let detail): return LF("error.write", detail)
        }
    }
}

struct Converted: Equatable {
    let output: URL
    let before: Int64
    let after: Int64
    /// アニメーションや複数ページのうち、最初の1枚だけを変換した
    let firstFrameOnly: Bool
}

/// 画像1枚を AVIF にする。macOS 標準の書き出しは 4:2:0 だけで、幅・高さが奇数だとほかのアプリで開けないファイルになるため、libavif を使う。
enum AvifEncoder {
    static let speed: Int32 = 6
    /// AV1 の1枚の上限
    static let maxSide = 65536

    static func convert(_ source: URL, quality: Int, threads: Int) throws -> Converted {
        guard let reader = CGImageSourceCreateWithURL(source as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary),
              CGImageSourceGetCount(reader) > 0 else { throw ConvertError.unreadable }
        let index = CGImageSourceGetPrimaryImageIndex(reader)
        guard let image = CGImageSourceCreateImageAtIndex(reader, index, nil) else { throw ConvertError.unreadable }
        let properties = CGImageSourceCopyPropertiesAtIndex(reader, index, nil) as? [CFString: Any]
        let orientation = (properties?[kCGImagePropertyOrientation] as? NSNumber)?.intValue ?? 1
        let data = try encode(image, orientation: orientation, quality: quality, threads: threads)
        let output = try write(data, beside: source)
        let type = CGImageSourceGetType(reader).flatMap { UTType($0 as String) }
        let sequence = [UTType.gif, .png, .webP, .tiff].contains { type == $0 }
        return Converted(output: output, before: fileSize(source), after: Int64(data.count), firstFrameOnly: sequence && CGImageSourceGetCount(reader) > 1)
    }

    static func fileSize(_ url: URL) -> Int64 {
        ((try? FileManager.default.attributesOfItem(atPath: url.path)[.size]) as? NSNumber)?.int64Value ?? 0
    }

    static func encode(_ image: CGImage, orientation: Int, quality: Int, threads: Int) throws -> Data {
        let swaps = orientation >= 5 && orientation <= 8
        let width = swaps ? image.height : image.width, height = swaps ? image.width : image.height
        guard width > 0, height > 0 else { throw ConvertError.unreadable }
        guard width <= maxSide, height <= maxSide else { throw ConvertError.tooLarge }

        // 元の RGB プロファイルのまま描く。CMYK・グレー・HDR は変換する
        var space = CGColorSpace(name: CGColorSpace.sRGB)!
        if let own = image.colorSpace {
            if CGColorSpaceUsesITUR_2100TF(own) { space = CGColorSpace(name: CGColorSpace.displayP3)! }
            else if own.model == .rgb, own.supportsOutput, !CGColorSpaceUsesExtendedRange(own) { space = own }
        }
        let deep = image.bitsPerComponent > 8
        let bytesPerPixel = deep ? 8 : 4
        let hasAlpha = ![.none, .noneSkipFirst, .noneSkipLast].contains(image.alphaInfo)
        let info = CGImageAlphaInfo.premultipliedLast.rawValue | (deep ? CGBitmapInfo.byteOrder16Little.rawValue : 0)
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: deep ? 16 : 8, bytesPerRow: width * bytesPerPixel, space: space, bitmapInfo: info)
        else { throw ConvertError.tooLarge }
        context.interpolationQuality = .none
        context.concatenate(transform(orientation, CGFloat(width), CGFloat(height)))
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        guard let pixels = context.data else { throw ConvertError.tooLarge }

        guard let avif = avifImageCreate(UInt32(width), UInt32(height), deep ? 10 : 8, AVIF_PIXEL_FORMAT_YUV444) else { throw ConvertError.tooLarge }
        defer { avifImageDestroy(avif) }
        avif.pointee.yuvRange = AVIF_RANGE_FULL
        avif.pointee.matrixCoefficients = 6          // BT.601
        if space.name == CGColorSpace.sRGB {
            avif.pointee.colorPrimaries = 1          // BT.709
            avif.pointee.transferCharacteristics = 13 // sRGB
        } else if let icc = space.copyICCData() as Data? {
            try icc.withUnsafeBytes { try check(avifImageSetProfileICC(avif, $0.bindMemory(to: UInt8.self).baseAddress, icc.count)) }
        }
        var rgb = avifRGBImage()
        avifRGBImageSetDefaults(&rgb, avif)
        rgb.format = AVIF_RGB_FORMAT_RGBA
        rgb.depth = deep ? 16 : 8
        rgb.alphaPremultiplied = 1
        rgb.ignoreAlpha = hasAlpha ? 0 : 1
        rgb.pixels = pixels.assumingMemoryBound(to: UInt8.self)
        rgb.rowBytes = UInt32(context.bytesPerRow)
        try withExtendedLifetime(context) { try check(avifImageRGBToYUV(avif, &rgb)) }

        guard let encoder = avifEncoderCreate() else { throw ConvertError.tooLarge }
        defer { avifEncoderDestroy(encoder) }
        encoder.pointee.maxThreads = Int32(threads)
        encoder.pointee.speed = speed
        encoder.pointee.quality = Int32(quality)
        encoder.pointee.qualityAlpha = Int32(max(quality, 80))   // 透明の輪郭は荒れが目立つ
        encoder.pointee.autoTiling = 1
        var out = avifRWData()
        defer { avifRWDataFree(&out) }
        try check(avifEncoderWrite(encoder, avif, &out))
        return Data(bytes: out.data, count: out.size)
    }

    private static func check(_ result: avifResult) throws {
        guard result != AVIF_RESULT_OK else { return }
        throw ConvertError.encode(String(cString: avifResultToString(result)))
    }

    /// Exif の向きを画素に反映する（書き出しに向きの情報は残さない）
    private static func transform(_ orientation: Int, _ w: CGFloat, _ h: CGFloat) -> CGAffineTransform {
        switch orientation {
        case 2: return CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: w, ty: 0)
        case 3: return CGAffineTransform(a: -1, b: 0, c: 0, d: -1, tx: w, ty: h)
        case 4: return CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: h)
        case 5: return CGAffineTransform(a: 0, b: -1, c: -1, d: 0, tx: w, ty: h)
        case 6: return CGAffineTransform(a: 0, b: -1, c: 1, d: 0, tx: 0, ty: h)
        case 7: return CGAffineTransform(a: 0, b: 1, c: 1, d: 0, tx: 0, ty: 0)
        case 8: return CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: w, ty: 0)
        default: return .identity
        }
    }

    /// 元の画像と同じ場所に「名前.avif」。あれば「名前-2.avif」…。書き終えてから名前を付けるので、途中で止まっても壊れたファイルは残らない
    static func write(_ data: Data, beside source: URL) throws -> URL {
        let folder = source.deletingLastPathComponent(), name = source.deletingPathExtension().lastPathComponent
        let temporary = folder.appendingPathComponent(".avifdrop-\(UUID().uuidString)")
        do {
            try data.write(to: temporary)
            for number in 1... {
                let output = folder.appendingPathComponent(number == 1 ? "\(name).avif" : "\(name)-\(number).avif")
                do { try FileManager.default.moveItem(at: temporary, to: output); return output }
                catch CocoaError.fileWriteFileExists { continue }
            }
            fatalError("unreachable")
        } catch {
            try? FileManager.default.removeItem(at: temporary)
            throw ConvertError.write(error.localizedDescription)
        }
    }
}

/// ドロップされたファイル・フォルダーから、変換する画像を集める
enum ImageFinder {
    static let readable: Set<String> = Set((CGImageSourceCopyTypeIdentifiers() as? [String]) ?? [])
    static let excluded: Set<String> = ["public.avif", "public.avis", "com.adobe.pdf"]

    static func isImage(_ url: URL) -> Bool {
        guard let type = (try? url.resourceValues(forKeys: [.contentTypeKey]))?.contentType else { return false }
        return readable.contains(type.identifier) && !excluded.contains(type.identifier)
    }

    /// 戻り値の skipped は、直接ドロップされたのに変換できないファイルの数（フォルダーの中の画像以外は数えない）
    static func collect(_ urls: [URL]) -> (images: [URL], skipped: Int) {
        var images: [URL] = [], skipped = 0, seen = Set<String>()
        func add(_ url: URL) { if seen.insert(url.standardizedFileURL.path).inserted { images.append(url) } }
        for url in urls {
            let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey])
            if values?.isDirectory == true && values?.isPackage != true {
                let files = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.contentTypeKey, .isRegularFileKey], options: [.skipsHiddenFiles, .skipsPackageDescendants])
                let found = (files?.compactMap { $0 as? URL } ?? []).filter { (try? $0.resourceValues(forKeys: [.isRegularFileKey]))?.isRegularFile == true && isImage($0) }
                found.sorted { $0.path.localizedStandardCompare($1.path) == .orderedAscending }.forEach(add)
            } else if isImage(url) { add(url) } else { skipped += 1 }
        }
        return (images, skipped)
    }
}
