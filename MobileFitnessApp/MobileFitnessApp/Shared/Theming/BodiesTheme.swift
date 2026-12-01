//
//  BodiesTheme.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/9/26.
//

import SwiftUI

enum BodiesTheme: String, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case springCream = "Spring Cream"
    case xcode = "Xcode"
    case custom = "Custom"

    static var presets: [BodiesTheme] { [.light, .dark, .springCream, .xcode] }

    var displayName: String {
        switch self {
        case .springCream: "Spring"
        case .custom: CustomThemeStore.shared.activeTheme.name
        default: rawValue
        }
    }

    var colorScheme: ColorScheme {
        switch self {
        case .light, .springCream: .light
        case .dark, .xcode: .dark
        case .custom: CustomThemeStore.shared.activeTheme.colorScheme
        }
    }

    var accent: Color {
        switch self {
        case .light: .blue
        case .dark: Color(red: 1.00, green: 0.63, blue: 0.30)
        case .springCream: Color(red: 67.0 / 255, green: 176.0 / 255, blue: 42.0 / 255)
        case .xcode: Color(red: 0.76, green: 0.62, blue: 0.98)
        case .custom: CustomThemeStore.shared.activeTheme.accent
        }
    }

    var background: Color {
        switch self {
        case .light: Color(red: 0.95, green: 0.95, blue: 0.97)
        case .dark: Color(red: 0.07, green: 0.07, blue: 0.08)
        case .springCream: Color(red: 233.0 / 255, green: 233.0 / 255, blue: 230.0 / 255)
        case .xcode: Color(red: 0.12, green: 0.13, blue: 0.16)
        case .custom: CustomThemeStore.shared.activeTheme.background
        }
    }

    var surface: Color {
        switch self {
        case .light: .white
        case .dark: Color(red: 0.13, green: 0.13, blue: 0.14)
        case .springCream: Color(red: 0.98, green: 0.97, blue: 0.95)
        case .xcode: Color(red: 0.17, green: 0.18, blue: 0.22)
        case .custom: CustomThemeStore.shared.activeTheme.surface
        }
    }

    var usesCustomSurfaces: Bool { self != .light }
}

