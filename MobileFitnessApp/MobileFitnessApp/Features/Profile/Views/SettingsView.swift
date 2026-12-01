//
//  SettingsView.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/9/26.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.tabBottomScrollMargin) private var tabBottomScrollMargin

    @AppStorage(AppPreferences.userNameKey)
    private var userName = ""

    @AppStorage(AppPreferences.profileHeightCentimetersKey)
    private var heightCentimeters = 0.0

    @AppStorage(AppPreferences.profileWeightKilogramsKey)
    private var weightKilograms = 0.0

    @AppStorage(AppPreferences.profileAgeKey)
    private var age = 0

    @AppStorage(AppPreferences.profileLastHealthSyncKey)
    private var lastHealthSync = 0.0

    @AppStorage(AppPreferences.historyPreviewCountKey)
    private var historyPreviewCount = AppPreferences.defaultHistoryPreviewCount

    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds

    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    @AppStorage(AppPreferences.autoSaveRoutineSetsKey)
    private var autoSaveRoutineSets = true

    @State private var showingThemePicker = false
    @State private var isSyncingHealth = false
    @State private var healthSyncMessage: String?

    private let centimetersPerInch = 2.54
    private let kilogramsPerPound = 0.45359237

    var body: some View {
        Form {
            Section("Appearance") {
                Button {
                    showingThemePicker = true
                } label: {
                    LabeledContent("Theme", value: theme.displayName)
                }
            }
            .themeListRow()

            bodyStatsSection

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

            Section {
                Picker("Recent Workouts", selection: $historyPreviewCount) {
                    ForEach(AppPreferences.historyPreviewCounts, id: \.self) { count in
                        Text("\(count)").tag(count)
                    }
                }
                .tint(theme.accent)
                .id(theme)
            } header: {
                Text("History")
            } footer: {
                Text("Sets how many recent workouts appear on the History tab before the View All Workouts link.")
            }
            .themeListRow()

            WorkoutHistoryTransferSection()

#if DEBUG
            DeveloperHistorySection()
#endif
        }
        .contentMargins(.bottom, tabBottomScrollMargin, for: .scrollContent)
        .themeBackground()
        .navigationTitle("Settings")
        .themedBackButton()
        .sheet(isPresented: $showingThemePicker) {
            ThemePickerView(theme: $theme)
        }
    }

    private var bodyStatsSection: some View {
        Section {
            HStack {
                Text("Name")
                Spacer()
                TextField("—", text: $userName)
                    .textContentType(.name)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 180)
            }

            VStack(alignment: .leading, spacing: 10) {
                Button {
                    Task { await importFromHealth() }
                } label: {
                    HStack {
                        Label("Import from Apple Health", systemImage: "heart.text.square")
                        Spacer()
                        if isSyncingHealth {
                            ProgressView()
                        }
                    }
                }
                .disabled(isSyncingHealth || !HealthKitManager.isAvailable)
                .tint(theme.accent)

                if let healthSyncMessage {
                    Text(healthSyncMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else if !HealthKitManager.isAvailable {
                    Text("Apple Health data is unavailable on this device.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else if lastHealthSync > 0 {
                    Text("Last imported \(Date(timeIntervalSince1970: lastHealthSync).formatted(date: .abbreviated, time: .shortened)).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)

            heightRow

            HStack {
                Text("Body Weight")
                Spacer()
                TextField("—", value: displayedWeightBinding, format: .number.precision(.fractionLength(0...1)))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 90)
                Text(weightUnit.rawValue)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text("Age")
                Spacer()
                TextField("—", value: ageBinding, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 90)
                Text("yrs")
                    .foregroundStyle(.secondary)
            }

        } header: {
            Text("Body Stats")
        } footer: {
            Text("Import your measurements from Apple Health or enter them manually. Height and body weight follow the selected weight unit system.")
        }
        .themeListRow()
    }

    @ViewBuilder
    private var heightRow: some View {
        HStack {
            Text("Height")
            Spacer()

            if weightUnit == .pounds {
                TextField("—", value: feetBinding, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 50)
                Text("ft").foregroundStyle(.secondary)

                TextField("—", value: inchesBinding, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 50)
                Text("in").foregroundStyle(.secondary)
            } else {
                TextField(
                    "—",
                    value: heightCentimetersBinding,
                    format: .number.precision(.fractionLength(0...1))
                )
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)
                Text("cm").foregroundStyle(.secondary)
            }
        }
    }

    private var heightCentimetersBinding: Binding<Double?> {
        Binding(
            get: { heightCentimeters > 0 ? heightCentimeters : nil },
            set: { heightCentimeters = max($0 ?? 0, 0) }
        )
    }

    private var totalHeightInches: Int {
        Int((heightCentimeters / centimetersPerInch).rounded())
    }

    private var feetBinding: Binding<Int?> {
        Binding(
            get: { heightCentimeters > 0 ? totalHeightInches / 12 : nil },
            set: { feet in
                let inches = heightCentimeters > 0 ? totalHeightInches % 12 : 0
                heightCentimeters = Double(max(feet ?? 0, 0) * 12 + inches) * centimetersPerInch
            }
        )
    }

    private var inchesBinding: Binding<Int?> {
        Binding(
            get: { heightCentimeters > 0 ? totalHeightInches % 12 : nil },
            set: { inches in
                let feet = heightCentimeters > 0 ? totalHeightInches / 12 : 0
                let clampedInches = min(max(inches ?? 0, 0), 11)
                heightCentimeters = Double(feet * 12 + clampedInches) * centimetersPerInch
            }
        )
    }

    private var displayedWeightBinding: Binding<Double?> {
        Binding(
            get: {
                guard weightKilograms > 0 else { return nil }
                return weightUnit.displayedWeight(fromPounds: weightKilograms / kilogramsPerPound)
            },
            set: { value in
                let displayedValue = max(value ?? 0, 0)
                let pounds = weightUnit.storedPounds(from: displayedValue)
                weightKilograms = pounds * kilogramsPerPound
            }
        )
    }

    private var ageBinding: Binding<Int?> {
        Binding(
            get: { age > 0 ? age : nil },
            set: { age = min(max($0 ?? 0, 0), 120) }
        )
    }

    private func importFromHealth() async {
        isSyncingHealth = true
        healthSyncMessage = nil
        defer { isSyncingHealth = false }

        do {
            let profile = try await HealthKitManager.fetchProfile()
            guard !profile.isEmpty else {
                healthSyncMessage = "No height, weight or age was found in Apple Health. Check Health access or enter values manually."
                return
            }

            if let value = profile.heightCentimeters { heightCentimeters = value }
            if let value = profile.weightKilograms { weightKilograms = value }
            if let value = profile.age { age = value }
            lastHealthSync = Date().timeIntervalSince1970
        } catch {
            healthSyncMessage = "Couldn't read from Apple Health. Check its access settings or enter your details manually."
            print("Health import failed: \(error)")
        }
    }
}
