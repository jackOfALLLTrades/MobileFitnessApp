//
//  OnboardingView.swift
//  MobileFitnessApp
//
//  Created by Ryan Domathoti on 11/30/26.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage(AppPreferences.hasOnboardedKey) private var hasOnboarded = false
    @AppStorage(AppPreferences.userNameKey) private var userName = ""
    @AppStorage(AppPreferences.userAgeKey) private var userAge = 0
    @AppStorage(AppPreferences.userHeightInchesKey) private var userHeightInches = 0.0
    @AppStorage(AppPreferences.userWeightPoundsKey) private var userWeightPounds = 0.0
    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds

    @State private var name = ""
    @State private var age = ""
    @State private var height = ""
    @State private var weight = ""

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    private var isValid: Bool {
        !trimmedName.isEmpty
            && (Int(age) ?? 0) > 0
            && (Double(height) ?? 0) > 0
            && (Double(weight) ?? 0) > 0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("About You") {
                    TextField("Name", text: $name)
                    TextField("Age", text: $age)
                        .keyboardType(.numberPad)
                    TextField("Height (inches)", text: $height)
                        .keyboardType(.decimalPad)
                    TextField("Weight (\(weightUnit.rawValue))", text: $weight)
                        .keyboardType(.decimalPad)
                }
                .themeListRow()

                Section {
                    Button("Get Started", action: save)
                        .disabled(!isValid)
                }
                .themeListRow()
            }
            .themeBackground()
            .navigationTitle("Welcome")
        }
    }

    private func save() {
        userName = trimmedName
        userAge = Int(age) ?? 0
        userHeightInches = Double(height) ?? 0
        userWeightPounds = weightUnit.storedPounds(from: Double(weight) ?? 0)
        hasOnboarded = true
    }
}

#Preview {
    OnboardingView()
}
