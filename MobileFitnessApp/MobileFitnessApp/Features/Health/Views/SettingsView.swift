//
//  SettingsView.swift
//  MobileFitnessApp
//
//  Created by Kaden Brooks on 11/29/26.
//

import SwiftUI

enum UnitSystem: String, CaseIterable, Identifiable {
    case imperial = "Imperial"
    case metric = "Metric"

    var id: String { rawValue }
}

struct SettingsView: View {

    // MARK: - Stored Profile (metric internally, 0 means "not set")

    @AppStorage("profile.heightCm") private var heightCm: Double = 0
    @AppStorage("profile.weightKg") private var weightKg: Double = 0
    @AppStorage("profile.age") private var age: Int = 0
    @AppStorage("profile.units") private var unitsRaw: String = UnitSystem.imperial.rawValue
    @AppStorage("profile.lastHealthSync") private var lastHealthSync: Double = 0

    // MARK: - Local State

    @State private var isSyncing = false
    @State private var syncMessage: String?

    private var units: UnitSystem {
        UnitSystem(rawValue: unitsRaw) ?? .imperial
    }

    private let kgPerLb = 0.45359237
    private let cmPerInch = 2.54

    // MARK: - Content

    var body: some View {
        NavigationStack {
            Form {
                healthSection
                unitsSection
                bodyStatsSection
            }
            .navigationTitle("Settings")
        }
    }

    private var healthSection: some View {
        Section {
            Button {
                Task { await importFromHealth() }
            } label: {
                HStack {
                    Label("Import from Health", systemImage: "heart.text.square")

                    Spacer()

                    if isSyncing {
                        ProgressView()
                    }
                }
            }
            .disabled(isSyncing || !HealthKitManager.isAvailable)
        } footer: {
            if !HealthKitManager.isAvailable {
                Text("Health data isn't available on this device. Enter your details manually below.")
            } else if let syncMessage {
                Text(syncMessage)
            } else if lastHealthSync > 0 {
                Text("Last imported \(Date(timeIntervalSince1970: lastHealthSync).formatted(date: .abbreviated, time: .shortened)).")
            } else {
                Text("Pulls your latest height, weight and age from the Health app. You can still edit the values afterward.")
            }
        }
    }

    private var unitsSection: some View {
        Section("Units") {
            Picker("Units", selection: $unitsRaw) {
                ForEach(UnitSystem.allCases) { system in
                    Text(system.rawValue).tag(system.rawValue)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var bodyStatsSection: some View {
        Section("Body Stats") {
            heightRow

            HStack {
                Text("Weight")
                Spacer()
                TextField(
                    "—",
                    value: weightBinding,
                    format: .number.precision(.fractionLength(0...1))
                )
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)

                Text(units == .imperial ? "lb" : "kg")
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
        }
    }

    @ViewBuilder
    private var heightRow: some View {
        HStack {
            Text("Height")
            Spacer()

            if units == .imperial {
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
                    value: heightCmBinding,
                    format: .number.precision(.fractionLength(0...1))
                )
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 90)
                Text("cm").foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Bindings

    private var heightCmBinding: Binding<Double?> {
        Binding(
            get: { heightCm > 0 ? heightCm : nil },
            set: { heightCm = max($0 ?? 0, 0) }
        )
    }

    private var totalInches: Int {
        Int((heightCm / cmPerInch).rounded())
    }

    private var feetBinding: Binding<Int?> {
        Binding(
            get: { heightCm > 0 ? totalInches / 12 : nil },
            set: { newFeet in
                let inches = heightCm > 0 ? totalInches % 12 : 0
                heightCm = Double(max(newFeet ?? 0, 0) * 12 + inches) * cmPerInch
            }
        )
    }

    private var inchesBinding: Binding<Int?> {
        Binding(
            get: { heightCm > 0 ? totalInches % 12 : nil },
            set: { newInches in
                let feet = heightCm > 0 ? totalInches / 12 : 0
                let clamped = min(max(newInches ?? 0, 0), 11)
                heightCm = Double(feet * 12 + clamped) * cmPerInch
            }
        )
    }

    private var weightBinding: Binding<Double?> {
        Binding(
            get: {
                guard weightKg > 0 else { return nil }
                return units == .imperial ? weightKg / kgPerLb : weightKg
            },
            set: { newValue in
                let value = max(newValue ?? 0, 0)
                weightKg = units == .imperial ? value * kgPerLb : value
            }
        )
    }

    private var ageBinding: Binding<Int?> {
        Binding(
            get: { age > 0 ? age : nil },
            set: { age = min(max($0 ?? 0, 0), 120) }
        )
    }

    // MARK: - Health Import

    private func importFromHealth() async {
        isSyncing = true
        syncMessage = nil
        defer { isSyncing = false }

        do {
            let data = try await HealthKitManager.fetchProfile()

            guard !data.isEmpty else {
                syncMessage = "No height, weight or age found in Health. Check Health access in Settings, or enter values manually."
                return
            }

            // Only overwrite fields Health actually returned.
            if let value = data.heightCm { heightCm = value }
            if let value = data.weightKg { weightKg = value }
            if let value = data.age { age = value }

            lastHealthSync = Date().timeIntervalSince1970
        } catch {
            syncMessage = "Couldn't read from Health. You can enter your details manually."
            print("Health import failed: \(error)")
        }
    }
}

#Preview {
    SettingsView()
}
