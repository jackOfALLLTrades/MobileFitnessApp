//
//  SettingsView.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/9/26.
//

import SwiftUI

enum AppPreferences {
    static let historyPreviewCountKey = "historyPreviewCount"
    static let historyPreviewCounts = 3...5
    static let defaultHistoryPreviewCount = 5
    static let themeKey = "bodiesTheme"
    static let autoSaveRoutineSetsKey = "autoSaveRoutineSets"
    static let weightUnitKey = "workoutWeightUnit"
}

struct SettingsView: View {
    @AppStorage(AppPreferences.historyPreviewCountKey)
    private var historyPreviewCount = AppPreferences.defaultHistoryPreviewCount

    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds

    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    @AppStorage(AppPreferences.autoSaveRoutineSetsKey)
    private var autoSaveRoutineSets = true

    @State private var showingThemePicker = false

    var body: some View {
        Form {
            Section("History") {
                Picker("Recent Workouts", selection: $historyPreviewCount) {
                    ForEach(AppPreferences.historyPreviewCounts, id: \.self) { count in
                        Text("\(count)").tag(count)
                    }
                }
                .tint(theme.accent)
                .id(theme)
            }
            .themeListRow()

            Section("Workout Logging") {
                Picker("Weight Units", selection: $weightUnit) {
                    ForEach(WorkoutWeightUnit.allCases, id: \.self) { unit in
                        Text(unit.title).tag(unit)
                    }
                }
                .tint(theme.accent)
                .id(theme)
            }
            .themeListRow()

            Section {
                Toggle("Save Routine Set Counts", isOn: $autoSaveRoutineSets)
                    .tint(theme.accent)
            } header: {
                Text("Routines")
            } footer: {
                Text("When finishing a workout with the same exercises, automatically save its number of sets to the routine. Exercise changes still ask for confirmation.")
            }
            .themeListRow()

            Section("Appearance") {
                Button {
                    showingThemePicker = true
                } label: {
                    LabeledContent("Theme", value: theme.displayName)
                }
            }
            .themeListRow()

#if DEBUG
            DeveloperHistorySection()
#endif
        }
        .themeBackground()
        .navigationTitle("Settings")
        .themedBackButton()
        .sheet(isPresented: $showingThemePicker) {
            ThemePickerView(theme: $theme)
        }
    }
}
