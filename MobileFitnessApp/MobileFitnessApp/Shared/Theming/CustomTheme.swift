//
//  CustomTheme.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/30/26.
//

import Foundation
import Observation
import SwiftUI
import UIKit

struct CustomTheme: Codable, Equatable, Identifiable {
    let id: UUID
    var name: String
    var backgroundHex: String
    var surfaceHex: String
    var accentHex: String

    var background: Color { Color(hex: backgroundHex) ?? .black }
    var surface: Color { Color(hex: surfaceHex) ?? .gray }
    var accent: Color { Color(hex: accentHex) ?? .orange }

    var colorScheme: ColorScheme {
        background.relativeLuminance > 0.179 ? .light : .dark
    }

    init(
        id: UUID = UUID(),
        name: String,
        background: Color,
        surface: Color,
        accent: Color
    ) {
        self.id = id
        self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        backgroundHex = background.hexString
        surfaceHex = surface.hexString
        accentHex = accent.hexString
    }

    init(
        id: UUID = UUID(),
        name: String,
        backgroundHex: String,
        surfaceHex: String,
        accentHex: String
    ) {
        self.id = id
        self.name = name
        self.backgroundHex = backgroundHex
        self.surfaceHex = surfaceHex
        self.accentHex = accentHex
    }

    static let fallback = CustomTheme(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
        name: "Custom Theme",
        backgroundHex: "1E1B2E",
        surfaceHex: "2D2947",
        accentHex: "FFB86B"
    )

    static func validationMessage(
        background: Color,
        surface: Color,
        accent: Color
    ) -> String? {
        if background.isSimilar(to: surface) {
            return "Background and card colors are too similar."
        }
        if accent.isSimilar(to: background) || accent.isSimilar(to: surface) {
            return "Accent is too close to the background or card color."
        }

        let textColor: Color = background.relativeLuminance > 0.179 ? .black : .white
        if textColor.contrast(with: surface) < 4.5 {
            return "Text may be hard to read on the card color. Adjust the card brightness."
        }
        if accent.contrast(with: background) < 3 || accent.contrast(with: surface) < 3 {
            return "Accent may be hard to see. Choose a brighter or darker accent."
        }
        return nil
    }
}

@Observable
final class CustomThemeStore {
    static let shared = CustomThemeStore()

    private(set) var themes: [CustomTheme]
    private(set) var selectedThemeID: UUID?
    private(set) var lastPresetTheme: BodiesTheme

    var activeTheme: CustomTheme {
        if let selectedThemeID,
           let selected = themes.first(where: { $0.id == selectedThemeID }) {
            return selected
        }
        return themes.first ?? .fallback
    }

    private init() {
        let defaults = UserDefaults.standard
        let savedData = defaults.data(forKey: AppPreferences.customThemesKey)
        var loadedThemes = savedData.flatMap {
            try? JSONDecoder().decode([CustomTheme].self, from: $0)
        } ?? []

        var migratedLegacyTheme = false
        if loadedThemes.isEmpty,
           let background = defaults.string(forKey: AppPreferences.legacyCustomBackgroundKey),
           let surface = defaults.string(forKey: AppPreferences.legacyCustomSurfaceKey),
           let accent = defaults.string(forKey: AppPreferences.legacyCustomAccentKey) {
            loadedThemes = [CustomTheme(
                name: "My Custom Theme",
                backgroundHex: background,
                surfaceHex: surface,
                accentHex: accent
            )]
            migratedLegacyTheme = true
        }

        themes = loadedThemes

        let storedPreset = defaults.string(forKey: AppPreferences.lastPresetThemeKey)
            .flatMap(BodiesTheme.init(rawValue:))
            .flatMap { BodiesTheme.presets.contains($0) ? $0 : nil }
        let currentPreset = defaults.string(forKey: AppPreferences.themeKey)
            .flatMap(BodiesTheme.init(rawValue:))
            .flatMap { BodiesTheme.presets.contains($0) ? $0 : nil }
        lastPresetTheme = storedPreset ?? currentPreset ?? .light
        if storedPreset == nil {
            defaults.set(lastPresetTheme.rawValue, forKey: AppPreferences.lastPresetThemeKey)
        }

        let storedID = defaults.string(forKey: AppPreferences.selectedCustomThemeIDKey)
            .flatMap(UUID.init(uuidString:))
        if let storedID, themes.contains(where: { $0.id == storedID }) {
            selectedThemeID = storedID
        } else if defaults.string(forKey: AppPreferences.themeKey) == BodiesTheme.custom.rawValue {
            selectedThemeID = themes.first?.id
        } else {
            selectedThemeID = themes.first?.id
        }

        if migratedLegacyTheme {
            persistThemes()
            persistSelection()
        } else if storedID == nil, selectedThemeID != nil {
            persistSelection()
        }
    }

    func save(_ theme: CustomTheme) {
        if let index = themes.firstIndex(where: { $0.id == theme.id }) {
            themes[index] = theme
        } else {
            themes.append(theme)
        }
        persistThemes()
    }

    func select(_ id: UUID) {
        guard themes.contains(where: { $0.id == id }) else { return }
        selectedThemeID = id
        persistSelection()
    }

    func recordPresetSelection(_ preset: BodiesTheme) {
        guard BodiesTheme.presets.contains(preset) else { return }
        lastPresetTheme = preset
        UserDefaults.standard.set(preset.rawValue, forKey: AppPreferences.lastPresetThemeKey)
    }

    func delete(_ id: UUID) {
        themes.removeAll { $0.id == id }
        if selectedThemeID == id {
            selectedThemeID = themes.first?.id
            persistSelection()
        }
        persistThemes()
    }

    func containsTheme(named name: String, excludingID: UUID? = nil) -> Bool {
        let normalized = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return themes.contains {
            $0.id != excludingID
                && $0.name.caseInsensitiveCompare(normalized) == .orderedSame
        }
    }

    private func persistThemes() {
        guard let data = try? JSONEncoder().encode(themes) else { return }
        UserDefaults.standard.set(data, forKey: AppPreferences.customThemesKey)
    }

    private func persistSelection() {
        if let selectedThemeID {
            UserDefaults.standard.set(
                selectedThemeID.uuidString,
                forKey: AppPreferences.selectedCustomThemeIDKey
            )
        } else {
            UserDefaults.standard.removeObject(forKey: AppPreferences.selectedCustomThemeIDKey)
        }
    }
}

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

    var hexString: String {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        UIColor(self).getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        func channel(_ value: CGFloat) -> Int {
            Int((min(max(value, 0), 1) * 255).rounded(.toNearestOrAwayFromZero))
        }

        return String(
            format: "%02X%02X%02X",
            channel(red),
            channel(green),
            channel(blue)
        )
    }

    var relativeLuminance: Double {
        func linear(_ component: Double) -> Double {
            component <= 0.03928
                ? component / 12.92
                : pow((component + 0.055) / 1.055, 2.4)
        }

        let color = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        return 0.2126 * linear(Double(red))
            + 0.7152 * linear(Double(green))
            + 0.0722 * linear(Double(blue))
    }

    func contrast(with other: Color) -> Double {
        let first = relativeLuminance
        let second = other.relativeLuminance
        return (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    func isSimilar(to other: Color) -> Bool {
        let first = UIColor(self)
        let second = UIColor(other)
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        first.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        second.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return abs(r1 - r2) + abs(g1 - g2) + abs(b1 - b2) < 0.15
    }
}
