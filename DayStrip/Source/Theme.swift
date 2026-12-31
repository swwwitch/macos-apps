import AppKit
import SwiftUI

/// 開いたパネルの外観。閉じているときの表示は ClearStrip を参照
enum PanelTheme: String {
    case dark, light, system
    static let key = "panelTheme"
    static var current: Self { UserDefaults.standard.string(forKey: key).flatMap(Self.init) ?? .dark }
    /// nil はシステムに合わせる
    var appearance: NSAppearance? { self == .system ? nil : NSAppearance(named: self == .dark ? .darkAqua : .aqua) }
}

/// 閉じているときの表示の地を透過するか。macOS の外観（パネルの外観の設定とは別）ごとに選ぶ。透過しないときは黒
enum ClearStrip {
    static let lightKey = "clearInLight", darkKey = "clearInDark"
    /// 完全な透明ではクリックを受け取れない
    static let fill = Color.black.opacity(0.01)
}

/// macOS の外観。切り替えにすぐ追従する
@MainActor final class SystemLook: ObservableObject {
    @Published private(set) var isDark = true
    private var observer: NSKeyValueObservation?
    init() {
        observer = NSApp.observe(\.effectiveAppearance, options: [.initial, .new]) { [weak self] app, _ in
            MainActor.assumeIsolated {
                let dark = app.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                if let self, self.isDark != dark { self.isDark = dark }
            }
        }
    }
}

private func themed(_ dark: NSColor, _ light: NSColor) -> Color {
    Color(nsColor: NSColor(name: nil) { $0.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light })
}
private func rgb(_ red: Double, _ green: Double, _ blue: Double) -> NSColor { NSColor(srgbRed: red, green: green, blue: blue, alpha: 1) }
private func gray(_ value: Double) -> NSColor { rgb(value, value, value) }

private let inkColor = themed(gray(1), gray(0.07))
extension ShapeStyle where Self == Color {
    /// 文字と罫線。ダークでは白、ライトでは黒
    static var ink: Color { inkColor }
}
let panelFill = themed(gray(0), gray(0.89))
let panelEdge = themed(NSColor(white: 1, alpha: 0.32), NSColor(white: 0, alpha: 0.18))   // 暗い画面の上でも、パネルの端がわかるように
let cardEdge = themed(NSColor(white: 1, alpha: 0.17), NSColor(white: 0, alpha: 0.1))      // 欄の枠
let cardFill = themed(gray(0.155), gray(1))
let blockBase = themed(gray(0), gray(1))       // 予定の色の下地
let blockUnder = themed(gray(0.155), gray(1))    // 終わった予定が透けるときの下地
let formFill = themed(gray(0.22), gray(0.98))
let mustard = Color(.sRGB, red: 1, green: 0.79, blue: 0.2)            // 塗り（上に黒い文字）
let mustardText = themed(rgb(1, 0.79, 0.2), rgb(0.52, 0.36, 0))       // 文字
let mustardMark = themed(rgb(1, 0.79, 0.2), rgb(0.85, 0.57, 0))       // 線と点
let softRed = themed(rgb(1, 0.47, 0.43), rgb(0.78, 0.13, 0.1)), softBlue = themed(rgb(0.5, 0.72, 1), rgb(0.1, 0.36, 0.76))
