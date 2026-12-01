//
//  AppPreferences.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import Foundation

enum AppPreferences {
    
    //workout unit vars
    static let historyPreviewCountKey = "historyPreviewCount"
    static let historyPreviewCounts = 3...5
    static let defaultHistoryPreviewCount = 5
    static let themeKey = "bodiesTheme"
    static let autoSaveRoutineSetsKey = "autoSaveRoutineSets"
    static let weightUnitKey = "workoutWeightUnit"
    
    
    //user information vars
    static let hasOnboardedKey = "hasOnboarded"
    static let userNameKey = "userName"
    static let userAgeKey = "userAge"
    static let userHeightInchesKey = "userHeightInches"
    static let userWeightPoundsKey = "userWeightPounds"
    
    
    //theme vars
    static let customBackgroundKey = "customThemeBackground"
    static let customSurfaceKey = "customThemeSurface"
    static let customAccentKey = "customThemeAccent"
}

