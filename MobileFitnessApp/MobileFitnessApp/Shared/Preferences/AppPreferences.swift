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
    
    static let hasOnboardedKey = "hasOnboarded"
    static let userNameKey = "userName"
    static let userAgeKey = "userAge"
    static let userHeightInchesKey = "userHeightInches"
    static let userWeightPoundsKey = "userWeightPounds"
}

