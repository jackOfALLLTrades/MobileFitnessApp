//
//  CalorieEstimator.swift
//  MobileFitnessApp
//
//  Created by Kaden Brooks on 11/30/26.
//

import Foundation

/// Rough calorie estimate for a strength workout using the MET formula:
/// kcal = MET × body weight (kg) × duration (hours).
/// This is a gross estimate (it includes resting metabolism) and can easily be off by 20–30%.
enum CalorieEstimator {

    /// Upper bound on time attributed to each completed set (work + rest).
    /// Stops a workout left open or minimized for hours from inflating the estimate.
    static let maxSecondsPerCompletedSet: TimeInterval = 4 * 60

    struct ExerciseInput {
        let met: Double
        let completedSets: Int
    }

    static func estimateKcal(
        bodyWeightKg: Double,
        wallClockDuration: TimeInterval,
        exercises: [ExerciseInput]
    ) -> Double? {
        let totalSets = exercises.reduce(0) { $0 + $1.completedSets }

        guard bodyWeightKg > 0, wallClockDuration > 0, totalSets > 0 else {
            return nil
        }

        let duration = min(
            wallClockDuration,
            Double(totalSets) * maxSecondsPerCompletedSet
        )

        // Sets have no timestamps, so split the duration across exercises by completed-set share.
        var kcal = 0.0
        for exercise in exercises where exercise.completedSets > 0 {
            let share = Double(exercise.completedSets) / Double(totalSets)
            let hours = duration * share / 3600
            kcal += exercise.met * bodyWeightKg * hours
        }

        return kcal
    }
}

/// MET values for resistance training. Published values range roughly 3.5 (light) to 6.0 (vigorous);
/// the per-exercise assignments below are approximations meant to be tuned.
enum ExerciseMET {
    static let defaultMET = 3.5

    private static let nameOverrides: [String: Double] = [
        "squat": 6.0,
        "deadlift": 6.0,
        "romanian deadlift": 6.0
    ]

    private static let muscleGroupMET: [String: Double] = [
        "legs": 5.0,
        "back": 5.0,
        "chest": 4.5,
        "shoulders": 4.0,
        "core": 3.8,
        "biceps": 3.5,
        "triceps": 3.5
    ]

    static func met(forExerciseNamed name: String, muscleGroup: String?) -> Double {
        let nameKey = name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        if let value = nameOverrides[nameKey] {
            return value
        }

        if let groupKey = muscleGroup?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased(),
           let value = muscleGroupMET[groupKey] {
            return value
        }

        return defaultMET
    }
}
