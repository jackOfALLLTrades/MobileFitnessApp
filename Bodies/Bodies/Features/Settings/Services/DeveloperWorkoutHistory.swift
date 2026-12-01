//
//  DeveloperWorkoutHistory.swift
//  Bodies
//
//  Created by Brooks Coleman on 11/21/26.
//

#if DEBUG
import Foundation
import SwiftData

@MainActor
struct DeveloperWorkoutHistory {
    let modelContext: ModelContext

    private static let templates: [(name: String, exercises: [(name: String, weight: Double?, reps: Int)])] = [
        ("Push Day", [("Bench Press", 135, 8), ("Dumbbell Shoulder Press", 35, 10), ("Push-Up", nil, 12)]),
        ("Pull Day", [("Barbell Row", 95, 10), ("Pull-Up", nil, 6), ("Cable Face Pull", 30, 12)]),
        ("Leg Day", [("Squat", 155, 8), ("Romanian Deadlift", 115, 10), ("Plank", nil, 30)]),
        ("Upper Day", [("Incline Dumbbell Bench Press", 45, 10), ("Seated Cable Row", 85, 12), ("Lateral Raise", 15, 15)]),
        ("Lower Day", [("Leg Press", 180, 10), ("Leg Curl", 65, 12), ("Hanging Leg Raise", nil, 10)])
    ]

    func populate(calendar preferredCalendar: Calendar, now: Date = .now) throws -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = preferredCalendar.timeZone
        let year = calendar.component(.year, from: now)
        let month = calendar.component(.month, from: now)
        guard let august = calendar.date(from: DateComponents(
            year: month >= 8 ? year : year - 1, month: 8, day: 1, hour: 12
        )) else { return 0 }

        let daysUntilMonday = (9 - calendar.component(.weekday, from: august)) % 7
        guard let firstMonday = calendar.date(byAdding: .day, value: daysUntilMonday, to: august) else {
            return 0
        }

        // Only the old prefix safely identifies generated sessions for deletion.
        let existingWorkouts = try completedWorkouts()
        let previousDemos = existingWorkouts.filter { session in
            guard session.name.hasPrefix("Demo · ") else { return false }
            let sessionName = String(session.name.dropFirst("Demo · ".count))
            guard let template = Self.templates.first(where: { $0.name == sessionName }) else {
                return false
            }
            return session.exercises.sorted { $0.order < $1.order }.map(\.exerciseName)
                == template.exercises.map { $0.name }
        }
        for session in previousDemos {
            modelContext.delete(session)
        }
        let existingCurrentWorkouts = existingWorkouts.filter {
            !$0.name.hasPrefix("Demo · ")
        }

        var added = 0
        for week in 0...52 {
            let days = trainingDays(in: week)
            for (index, day) in days.enumerated() {
                guard let day else { continue }
                let offset = week * 7 + day
                guard let start = calendar.date(byAdding: .day, value: offset, to: firstMonday) else { continue }
                let end = start.addingTimeInterval(Double(40 + (offset % 5) * 5) * 60)
                guard end <= now else { continue }

                let template = Self.templates[index]
                let alreadyPopulated = existingCurrentWorkouts.contains { session in
                    session.name == template.name
                        && session.startDate == start
                        && session.exercises.sorted { $0.order < $1.order }.map(\.exerciseName)
                            == template.exercises.map { $0.name }
                }
                guard !alreadyPopulated else { continue }

                let session = WorkoutSession(name: template.name, startDate: start)
                session.endDate = end
                session.isCompleted = true
                modelContext.insert(session)

                for (index, entry) in template.exercises.enumerated() {
                    let exercise = WorkoutExercise(
                        exerciseName: entry.name,
                        order: index,
                        loggingMode: ExerciseCatalog.loggingMode(for: entry.name)
                    )
                    exercise.session = session
                    modelContext.insert(exercise)

                    for setIndex in 0..<3 {
                        let set = WorkoutSet(
                            weight: entry.weight.map { $0 + Double(offset / 14) * 5 },
                            reps: entry.reps,
                            order: setIndex
                        )
                        set.isCompleted = true
                        set.workoutExercise = exercise
                        modelContext.insert(set)
                    }
                }
                added += 1
            }
        }

        if added > 0 || !previousDemos.isEmpty { try save() }
        return added
    }

    func populateRoutines() throws -> Int {
        // Demo routine creation may be the first feature to access the catalog.
        ExerciseCatalog.seed(into: modelContext)

        let routines = try modelContext.fetch(FetchDescriptor<Routine>())
        let existingNames = Set(routines.map { normalizedName($0.name) })
        let exercises = try modelContext.fetch(FetchDescriptor<Exercise>())
        let exercisesByName = Dictionary(grouping: exercises, by: { normalizedName($0.name) })

        let missingExercises = Self.templates
            .flatMap { $0.exercises.map(\.name) }
            .filter { exercisesByName[normalizedName($0)] == nil }
        guard missingExercises.isEmpty else {
            throw DeveloperWorkoutHistoryError.missingExercises(missingExercises)
        }

        var nextSortOrder = (routines.map(\.sortOrder).max() ?? -1) + 1
        var added = 0

        for template in Self.templates where !existingNames.contains(normalizedName(template.name)) {
            let routine = Routine(name: template.name, sortOrder: nextSortOrder)
            nextSortOrder += 1
            modelContext.insert(routine)

            for (index, entry) in template.exercises.enumerated() {
                guard let exercise = exercisesByName[normalizedName(entry.name)]?.first else { continue }
                let link = RoutineExercise(exercise: exercise, order: index, plannedSets: 3)
                link.routine = routine
                modelContext.insert(link)
            }
            added += 1
        }

        if added > 0 { try save() }
        return added
    }

    private func trainingDays(in week: Int) -> [Int?] {
        switch week % 7 {
        case 2: [0, 1, 3, 4, 6]
        case 4: [0, 2, 3, 5, nil]
        case 6: [1, 2, 3, nil, 6]
        default: [0, 1, 2, 4, 5]
        }
    }

    func clear() throws -> Int {
        let workouts = try completedWorkouts()
        for workout in workouts {
            modelContext.delete(workout)
        }
        if !workouts.isEmpty { try save() }
        return workouts.count
    }

    private func completedWorkouts() throws -> [WorkoutSession] {
        try modelContext.fetch(FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.isCompleted }
        ))
    }

    private func save() throws {
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    private func normalizedName(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}

private enum DeveloperWorkoutHistoryError: LocalizedError {
    case missingExercises([String])

    var errorDescription: String? {
        switch self {
        case .missingExercises(let names):
            "Couldn’t create demo routines because these exercises are missing: \(names.joined(separator: ", "))."
        }
    }
}
#endif
