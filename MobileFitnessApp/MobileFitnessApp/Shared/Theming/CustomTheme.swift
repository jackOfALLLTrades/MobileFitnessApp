//
//  CustomTheme.swift
//  MobileFitnessApp
//
//  Created by Ryan Domathoti on 11/30/26.
//

import SwiftUI
import Observation

// MARK: - Color helpers

extension Color {
    init?(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard cleaned.count == 6, let value = UInt32(cleaned, radix: 16) else { return nil }
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }

    fileprivate var rgb: (r: Double, g: Double, b: Double) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        func clamp(_ c: CGFloat) -> Double { Double(min(max(c, 0), 1)) }
        return (clamp(r), clamp(g), clamp(b))
    }

    var hexString: String {
        let c = rgb
        return String(
            format: "%02X%02X%02X",
            Int((c.r * 255).rounded()),
            Int((c.g * 255).rounded()),
            Int((c.b * 255).rounded())
        )
    }

    /// WCAG relative luminance (0 = black, 1 = white).
    var relativeLuminance: Double {
        func linear(_ c: Double) -> Double {
            c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        let c = rgb
        return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b)
    }

    /// True when two colors are close enough to look the same.
    func isSimilar(to other: Color) -> Bool {
        let a = rgb, b = other.rgb
        return abs(a.r - b.r) + abs(a.g - b.g) + abs(a.b - b.b) < 0.15
    }

    func contrast(with other: Color) -> Double {
        let a = relativeLuminance, b = other.relativeLuminance
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}

// MARK: - Custom theme storage

@Observable
final class CustomThemeStore {
    static let shared = CustomThemeStore()

    private static let defaultBackground = Color(hex: "1E1B2E") ?? .black
    private static let defaultSurface = Color(hex: "2D2947") ?? .gray
    private static let defaultAccent = Color(hex: "FFB86B") ?? .orange

    private(set) var background: Color
    private(set) var surface: Color
    private(set) var accent: Color

    private init() {
        let defaults = UserDefaults.standard
        background = Color(hex: defaults.string(forKey: AppPreferences.customBackgroundKey) ?? "")
            ?? Self.defaultBackground
        surface = Color(hex: defaults.string(forKey: AppPreferences.customSurfaceKey) ?? "")
            ?? Self.defaultSurface
        accent = Color(hex: defaults.string(forKey: AppPreferences.customAccentKey) ?? "")
            ?? Self.defaultAccent
    }

    /// Light backgrounds get dark text, dark backgrounds get light text.
    var colorScheme: ColorScheme {
        background.relativeLuminance > 0.179 ? .light : .dark
    }

    func save(background: Color, surface: Color, accent: Color) {
        self.background = background
        self.surface = surface
        self.accent = accent

        let defaults = UserDefaults.standard
        defaults.set(background.hexString, forKey: AppPreferences.customBackgroundKey)
        defaults.set(surface.hexString, forKey: AppPreferences.customSurfaceKey)
        defaults.set(accent.hexString, forKey: AppPreferences.customAccentKey)
    }

    /// Returns a reason the colors can't be used, or nil if they're fine.
    static func validationMessage(background: Color, surface: Color, accent: Color) -> String? {
        if background.isSimilar(to: surface) {
            return "Background and card colors are too similar."
        }
        if accent.isSimilar(to: background) || accent.isSimilar(to: surface) {
            return "Accent is too close to the background or card color."
        }

        let text: Color = background.relativeLuminance > 0.179 ? .black : .white
        if text.contrast(with: surface) < 4.5 {
            return "Text would be hard to read on the card color. Make the card closer to the background's brightness."
        }
        if accent.contrast(with: background) < 3 || accent.contrast(with: surface) < 3 {
            return "Accent is hard to see on your background. Pick a brighter or darker accent."
        }
        return nil
    }
}
