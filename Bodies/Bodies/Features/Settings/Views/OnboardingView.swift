//
//  OnboardingView.swift
//  Bodies
//
//  Created by Ryan Domathoti on 11/30/26.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage(AppPreferences.hasOnboardedKey) private var hasOnboarded = false
#if DEBUG
    @AppStorage(AppPreferences.showOnboardingDemoKey)
    private var showOnboardingDemo = false
#endif
    @AppStorage(AppPreferences.userNameKey) private var savedName = ""
    @AppStorage(AppPreferences.profileHeightCentimetersKey)
    private var savedHeightCentimeters = 0.0
    @AppStorage(AppPreferences.profileWeightKilogramsKey)
    private var savedWeightKilograms = 0.0
    @AppStorage(AppPreferences.profileAgeKey) private var savedAge = 0
    @AppStorage(AppPreferences.profileLastHealthSyncKey)
    private var lastHealthSync = 0.0
    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light

    @State private var name = ""
    @State private var age: Int?
    @State private var heightCentimeters: Double?
    @State private var heightFeet: Int?
    @State private var heightInches: Int?
    @State private var weight: Double?
    @State private var isImportingHealth = false
    @State private var healthMessage: String?

    private let centimetersPerInch = 2.54
    private let kilogramsPerPound = 0.45359237

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isValid: Bool {
        !trimmedName.isEmpty
            && (age ?? 0) > 0
            && (heightCentimeters ?? 0) > 0
            && (weight ?? 0) > 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    welcomeCard
                    healthImportCard
                    profileDetailsCard
                    getStartedButton

                    Text("You can update your details anytime in Settings.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 8)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 18)
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
            .background(theme.background.ignoresSafeArea())
#if DEBUG
            .toolbar(showOnboardingDemo ? .visible : .hidden, for: .navigationBar)
            .toolbar {
                if showOnboardingDemo {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            showOnboardingDemo = false
                        }
                    }
                }
            }
#else
            .toolbar(.hidden, for: .navigationBar)
#endif
        }
        .tint(theme.accent)
    }

    private var welcomeCard: some View {
        onboardingCard {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 11) {
                    Image(systemName: "figure.strengthtraining.traditional")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(theme.accent)
                        .frame(width: 46, height: 46)
                        .background(theme.accent.opacity(0.12), in: Circle())

                    VStack(alignment: .leading, spacing: 3) {
                        Text("BODIES")
                            .font(.subheadline.weight(.heavy))
                            .tracking(2)
                        Text("BUILD. BODIES. BETTER.")
                            .font(.caption2.weight(.bold))
                            .tracking(1)
                            .foregroundStyle(.secondary)
                    }
                }

                VStack(alignment: .leading, spacing: 7) {
                    Text("Your training starts here.")
                        .font(.largeTitle.bold())
                        .fixedSize(horizontal: false, vertical: true)

                    Text("Create your profile to make every workout feel like yours.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var healthImportCard: some View {
        onboardingCard {
            VStack(alignment: .leading, spacing: 12) {
                Button {
                    Task { await importFromHealth() }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "heart.text.square.fill")
                            .font(.title2)
                            .foregroundStyle(theme.accent)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Use Apple Health")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text("Fill in your age, height, and weight")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 8)

                        if isImportingHealth {
                            ProgressView()
                        } else {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.title3)
                                .foregroundStyle(theme.accent)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isImportingHealth || !HealthKitManager.isAvailable)
                .opacity(HealthKitManager.isAvailable ? 1 : 0.55)

                if let healthMessage {
                    Text(healthMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else if !HealthKitManager.isAvailable {
                    Text("Apple Health is available on iPhone. You can enter your details below.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var profileDetailsCard: some View {
        onboardingCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("YOUR PROFILE")
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)

                TextField("Name", text: $name)
                    .textContentType(.name)
                    .font(.body)
                    .padding(.vertical, 3)

                fieldDivider
                ageRow
                fieldDivider
                heightRow
                fieldDivider
                weightRow
            }
        }
    }

    private var ageRow: some View {
        HStack {
            Text("Age")
                .font(.subheadline.weight(.medium))
            Spacer()
            TextField("—", value: $age, format: .number)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 80)
                .monospacedDigit()
            Text("yrs")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var heightRow: some View {
        HStack {
            Text("Height")
                .font(.subheadline.weight(.medium))
            Spacer(minLength: 8)

            if weightUnit == .pounds {
                TextField("—", value: feetBinding, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 42)
                    .monospacedDigit()
                Text("ft")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TextField("—", value: inchesBinding, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 42)
                    .monospacedDigit()
                Text("in")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                TextField(
                    "—",
                    value: heightCentimetersBinding,
                    format: .number.precision(.fractionLength(0...1))
                )
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 80)
                .monospacedDigit()
                Text("cm")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var weightRow: some View {
        HStack {
            Text("Body Weight")
                .font(.subheadline.weight(.medium))
            Spacer()
            TextField(
                "—",
                value: $weight,
                format: .number.precision(.fractionLength(0...1))
            )
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: 80)
            .monospacedDigit()
            Text(weightUnit.rawValue)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var getStartedButton: some View {
        Button(action: saveProfile) {
            HStack(spacing: 9) {
                Text("Get Started")
                Image(systemName: "arrow.right")
                    .font(.subheadline.weight(.bold))
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
        }
        .buttonStyle(.borderedProminent)
        .tint(theme.accent)
        .disabled(!isValid)
        .opacity(isValid ? 1 : 0.65)
    }

    private var fieldDivider: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.08))
            .frame(height: 1)
    }

    private func onboardingCard<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.surface, in: RoundedRectangle(cornerRadius: 24))
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(theme.accent.opacity(0.16), lineWidth: 1)
            }
    }

    private var heightCentimetersBinding: Binding<Double?> {
        Binding(
            get: { heightCentimeters.flatMap { $0 > 0 ? $0 : nil } },
            set: { centimeters in
                heightCentimeters = centimeters.flatMap { $0 > 0 ? $0 : nil }
                syncImperialHeightFields()
            }
        )
    }

    private var feetBinding: Binding<Int?> {
        Binding(
            get: { heightFeet },
            set: { feet in
                heightFeet = feet.map { max($0, 0) }
                updateHeightFromImperialFields()
            }
        )
    }

    private var inchesBinding: Binding<Int?> {
        Binding(
            get: { heightInches },
            set: { inches in
                heightInches = inches.map { min(max($0, 0), 11) }
                updateHeightFromImperialFields()
            }
        )
    }

    private func updateHeightFromImperialFields() {
        guard heightFeet != nil || heightInches != nil else {
            heightCentimeters = nil
            return
        }

        let totalInches = max(heightFeet ?? 0, 0) * 12
            + min(max(heightInches ?? 0, 0), 11)
        heightCentimeters = Double(totalInches) * centimetersPerInch
    }

    private func syncImperialHeightFields() {
        guard let heightCentimeters, heightCentimeters > 0 else {
            heightFeet = nil
            heightInches = nil
            return
        }

        let totalInches = Int((heightCentimeters / centimetersPerInch).rounded())
        heightFeet = totalInches / 12
        heightInches = totalInches % 12
    }

    private func saveProfile() {
#if DEBUG
        if showOnboardingDemo {
            hasOnboarded = true
            showOnboardingDemo = false
            return
        }
#endif
        savedName = trimmedName
        savedAge = min(max(age ?? 0, 0), 120)
        savedHeightCentimeters = max(heightCentimeters ?? 0, 0)
        let pounds = weightUnit.storedPounds(from: max(weight ?? 0, 0))
        savedWeightKilograms = pounds * kilogramsPerPound
        hasOnboarded = true
    }

    private func importFromHealth() async {
        isImportingHealth = true
        healthMessage = nil
        defer { isImportingHealth = false }

        do {
            let profile = try await HealthKitManager.fetchProfile()
            guard !profile.isEmpty else {
                healthMessage = "No height, weight or age was found in Apple Health. Check Health access or enter values manually."
                return
            }

            if let value = profile.heightCentimeters {
                heightCentimeters = value
                syncImperialHeightFields()
            }
            if let value = profile.weightKilograms {
                let pounds = value / kilogramsPerPound
                weight = weightUnit.displayedWeight(fromPounds: pounds)
            }
            if let value = profile.age { age = value }
            lastHealthSync = Date().timeIntervalSince1970
            healthMessage = "Profile details imported from Apple Health."
        } catch {
            healthMessage = "Couldn't read from Apple Health. Check its access settings or enter your details manually."
            print("Onboarding Health import failed: \(error)")
        }
    }
}

#Preview {
    OnboardingView()
}
