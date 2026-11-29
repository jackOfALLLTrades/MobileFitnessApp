//
//  HealthKitManager.swift
//  MobileFitnessApp
//
//  Created by Kaden Brooks on 11/29/26.
//

import Foundation
import HealthKit

struct HealthProfileData {
    var heightCm: Double?
    var weightKg: Double?
    var age: Int?

    var isEmpty: Bool {
        heightCm == nil && weightKg == nil && age == nil
    }
}

enum HealthKitManager {
    private static let store = HKHealthStore()

    static var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    static func fetchProfile() async throws -> HealthProfileData {
        let heightType = HKQuantityType(.height)
        let weightType = HKQuantityType(.bodyMass)
        let birthdayType = HKCharacteristicType(.dateOfBirth)

        try await store.requestAuthorization(
            toShare: [],
            read: [heightType, weightType, birthdayType]
        )

        var result = HealthProfileData()

        if let meters = try await latestValue(for: heightType, unit: .meter()) {
            result.heightCm = meters * 100
        }

        if let kilograms = try await latestValue(for: weightType, unit: .gramUnit(with: .kilo)) {
            result.weightKg = kilograms
        }

        // Throws if the user hasn't set a birthday or denied access; treat as "no data".
        if let components = try? store.dateOfBirthComponents(),
           let birthDate = Calendar.current.date(from: components) {
            result.age = Calendar.current
                .dateComponents([.year], from: birthDate, to: Date())
                .year
        }

        return result
    }

    private static func latestValue(
        for type: HKQuantityType,
        unit: HKUnit
    ) async throws -> Double? {
        try await withCheckedThrowingContinuation { continuation in
            let sort = NSSortDescriptor(
                key: HKSampleSortIdentifierEndDate,
                ascending: false
            )

            let query = HKSampleQuery(
                sampleType: type,
                predicate: nil,
                limit: 1,
                sortDescriptors: [sort]
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                let sample = samples?.first as? HKQuantitySample
                continuation.resume(returning: sample?.quantity.doubleValue(for: unit))
            }

            store.execute(query)
        }
    }
}
