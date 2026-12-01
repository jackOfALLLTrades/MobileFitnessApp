//
//  ExerciseCatalog.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/4/26.
//

import Foundation
import SwiftData

struct ExerciseDefinition {
    let name: String
    let muscleGroup: String
    var loggingMode: ExerciseLoggingMode = .weighted
}

enum ExerciseCatalog {

    static let builtInExercises: [ExerciseDefinition] = [

        // Chest
        ExerciseDefinition(name: "Bench Press", muscleGroup: "Chest"),
        ExerciseDefinition(name: "Incline Bench Press", muscleGroup: "Chest"),
        ExerciseDefinition(name: "Dumbbell Bench Press", muscleGroup: "Chest"),
        ExerciseDefinition(name: "Chest Fly", muscleGroup: "Chest"),
        ExerciseDefinition(name: "Cable Crossover", muscleGroup: "Chest"),
        ExerciseDefinition(name: "Push-Up", muscleGroup: "Chest", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Weighted Push-Up", muscleGroup: "Chest"),
        ExerciseDefinition(name: "Incline Push-Up", muscleGroup: "Chest", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Incline Dumbbell Bench Press", muscleGroup: "Chest"),
        ExerciseDefinition(name: "Dumbbell Fly", muscleGroup: "Chest"),
        ExerciseDefinition(name: "Cable Chest Press", muscleGroup: "Chest"),
        ExerciseDefinition(name: "Banded Chest Press", muscleGroup: "Chest"),

        // Back
        ExerciseDefinition(name: "Barbell Row", muscleGroup: "Back"),
        ExerciseDefinition(name: "Lat Pulldown", muscleGroup: "Back"),
        ExerciseDefinition(name: "Pull-Up", muscleGroup: "Back", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Weighted Pull-Up", muscleGroup: "Back"),
        ExerciseDefinition(name: "Seated Cable Row", muscleGroup: "Back"),
        ExerciseDefinition(name: "Deadlift", muscleGroup: "Back"),
        ExerciseDefinition(name: "Chin-Up", muscleGroup: "Back", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Weighted Chin-Up", muscleGroup: "Back"),
        ExerciseDefinition(name: "Inverted Row", muscleGroup: "Back", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Single-Arm Dumbbell Row", muscleGroup: "Back"),
        ExerciseDefinition(name: "Straight-Arm Cable Pulldown", muscleGroup: "Back"),
        ExerciseDefinition(name: "Banded Row", muscleGroup: "Back"),
        ExerciseDefinition(name: "Banded Lat Pulldown", muscleGroup: "Back"),

        // Shoulders
        ExerciseDefinition(name: "Overhead Press", muscleGroup: "Shoulders"),
        ExerciseDefinition(name: "Lateral Raise", muscleGroup: "Shoulders"),
        ExerciseDefinition(name: "Front Raise", muscleGroup: "Shoulders"),
        ExerciseDefinition(name: "Reverse Fly", muscleGroup: "Shoulders"),
        ExerciseDefinition(name: "Dumbbell Shoulder Press", muscleGroup: "Shoulders"),
        ExerciseDefinition(name: "Cable Lateral Raise", muscleGroup: "Shoulders"),
        ExerciseDefinition(name: "Cable Face Pull", muscleGroup: "Shoulders"),
        ExerciseDefinition(name: "Banded Pull-Apart", muscleGroup: "Shoulders"),

        // Biceps
        ExerciseDefinition(name: "Bicep Curl", muscleGroup: "Biceps"),
        ExerciseDefinition(name: "Hammer Curl", muscleGroup: "Biceps"),
        ExerciseDefinition(name: "Preacher Curl", muscleGroup: "Biceps"),
        ExerciseDefinition(name: "Incline Dumbbell Curl", muscleGroup: "Biceps"),
        ExerciseDefinition(name: "Cable Bicep Curl", muscleGroup: "Biceps"),
        ExerciseDefinition(name: "Banded Bicep Curl", muscleGroup: "Biceps"),

        // Triceps
        ExerciseDefinition(name: "Tricep Pushdown", muscleGroup: "Triceps"),
        ExerciseDefinition(name: "Skull Crusher", muscleGroup: "Triceps"),
        ExerciseDefinition(name: "Overhead Tricep Extension", muscleGroup: "Triceps"),
        ExerciseDefinition(name: "Dip", muscleGroup: "Triceps", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Weighted Dip", muscleGroup: "Triceps"),
        ExerciseDefinition(name: "Close-Grip Push-Up", muscleGroup: "Triceps", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Cable Overhead Tricep Extension", muscleGroup: "Triceps"),
        ExerciseDefinition(name: "Dumbbell Tricep Kickback", muscleGroup: "Triceps"),
        ExerciseDefinition(name: "Banded Tricep Pushdown", muscleGroup: "Triceps"),

        // Legs
        ExerciseDefinition(name: "Squat", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Leg Press", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Leg Extension", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Leg Curl", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Romanian Deadlift", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Lunge", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Calf Raise", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Bodyweight Squat", muscleGroup: "Legs", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Glute Bridge", muscleGroup: "Legs", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Weighted Glute Bridge", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Goblet Squat", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Dumbbell Romanian Deadlift", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Dumbbell Bulgarian Split Squat", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Dumbbell Step-Up", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Cable Pull-Through", muscleGroup: "Legs"),
        ExerciseDefinition(name: "Banded Lateral Walk", muscleGroup: "Legs"),

        // Core
        ExerciseDefinition(name: "Russian Twist", muscleGroup: "Core"),
        ExerciseDefinition(name: "Side Plank", muscleGroup: "Core", loggingMode: .timed),
        ExerciseDefinition(name: "Plank", muscleGroup: "Core", loggingMode: .timed),
        ExerciseDefinition(name: "Crunch", muscleGroup: "Core", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Weighted Crunch", muscleGroup: "Core"),
        ExerciseDefinition(name: "Hanging Leg Raise", muscleGroup: "Core", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Reverse Crunch", muscleGroup: "Core", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Lying Leg Raise", muscleGroup: "Core", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Dead Bug", muscleGroup: "Core", loggingMode: .bodyweight),
        ExerciseDefinition(name: "Cable Crunch", muscleGroup: "Core"),
        ExerciseDefinition(name: "Cable Pallof Press", muscleGroup: "Core"),
        ExerciseDefinition(name: "Banded Pallof Press", muscleGroup: "Core")
    ]

    static func loggingMode(for name: String) -> ExerciseLoggingMode {
        builtInExercises.first {
            $0.name.caseInsensitiveCompare(name) == .orderedSame
        }?.loggingMode ?? .weighted
    }

    static func seed(into context: ModelContext) {
        do {
            var existingExercises = try context.fetch(
                FetchDescriptor<Exercise>()
            )

            for definition in builtInExercises {
                let normalizedName = definition.name
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased()

                let matches = existingExercises.filter {
                    $0.name.trimmingCharacters(in: .whitespacesAndNewlines)
                        .lowercased() == normalizedName
                }

                if let existingExercise = matches.first {
                    existingExercise.isBuiltIn = true
                    existingExercise.muscleGroup = definition.muscleGroup
                    existingExercise.loggingMode = definition.loggingMode

                    // Repair earlier duplicate seeds without cascading away routine entries.
                    for duplicate in matches.dropFirst() {
                        for usage in Array(duplicate.routineUsages) {
                            usage.exercise = existingExercise
                        }
                        context.delete(duplicate)
                    }
                } else {
                    let exercise = Exercise(
                        name: definition.name,
                        muscleGroup: definition.muscleGroup,
                        isBuiltIn: true,
                        loggingMode: definition.loggingMode
                    )

                    context.insert(exercise)
                    existingExercises.append(exercise)
                }
            }

            try context.save()

        } catch {
            print("Failed to seed exercise catalog: \(error)")
        }
    }

}
