//
//  HealthKitManager.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/30/26.
//

import Foundation
import HealthKit

struct HealthProfileData {
    var heightCentimeters: Double?
    var weightKilograms: Double?
    var age: Int?

    var isEmpty: Bool {
        heightCentimeters == nil && weightKilograms == nil && age == nil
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

        var profile = HealthProfileData()

        if let meters = try await latestValue(for: heightType, unit: .meter()) {
            profile.heightCentimeters = meters * 100
        }

        if let kilograms = try await latestValue(
            for: weightType,
            unit: .gramUnit(with: .kilo)
        ) {
            profile.weightKilograms = kilograms
        }

        if let components = try? store.dateOfBirthComponents(),
           let birthDate = Calendar.current.date(from: components) {
            profile.age = Calendar.current
                .dateComponents([.year], from: birthDate, to: Date())
                .year
        }

        return profile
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
                continuation.resume(
                    returning: sample?.quantity.doubleValue(for: unit)
                )
            }

            store.execute(query)
        }
    }
}
