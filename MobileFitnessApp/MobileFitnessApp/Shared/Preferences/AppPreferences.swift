//
//  AppPreferences.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import Foundation

enum AppPreferences {
    static let historyPreviewCountKey = "historyPreviewCount"
    static let historyPreviewCounts = 3...5
    static let defaultHistoryPreviewCount = 5
    static let themeKey = "bodiesTheme"
    static let autoSaveRoutineSetsKey = "autoSaveRoutineSets"
    static let weightUnitKey = "workoutWeightUnit"
    static let progressExerciseKey = "progress.selectedExercise"
    static let profileHeightCentimetersKey = "profile.heightCm"
    static let profileWeightKilogramsKey = "profile.weightKg"
    static let profileAgeKey = "profile.age"
    static let profileLastHealthSyncKey = "profile.lastHealthSync"
    static let hasOnboardedKey = "hasOnboarded"
    static let userNameKey = "userName"
    static let showOnboardingDemoKey = "developer.showOnboardingDemo"
    static let customThemesKey = "customThemes.v1"
    static let selectedCustomThemeIDKey = "customThemes.selectedID"
    static let lastPresetThemeKey = "customThemes.lastPreset"

    // Legacy keys used by the single-custom-theme implementation.
    static let legacyCustomBackgroundKey = "customThemeBackground"
    static let legacyCustomSurfaceKey = "customThemeSurface"
    static let legacyCustomAccentKey = "customThemeAccent"
}

