//
//  ActiveWorkoutViewModel.swift
//  Bodies
//
//  Created by Brooks Coleman on 11/5/26.
//

import SwiftUI
import Observation
import SwiftData

/// Performs edits to the active workout. Presentation and navigation stay in the view.
@MainActor
@Observable
final class ActiveWorkoutViewModel {
    // MARK: - Draft State and Dependencies
    
    // Keep partially typed values (such as "17.") intact while numeric changes wait to save.
    private var weightDrafts: [PersistentIdentifier: (text: String, unit: WorkoutWeightUnit)] = [:]
    private var repsDrafts: [PersistentIdentifier: String] = [:]
    private var announcedPersonalRecords: [String: Double] = [:]
    private var pendingSaveTask: Task<Void, Never>?
    
    private let modelContext: ModelContext
    
    // MARK: - Initialization
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    // MARK: - Exercise Management
    
    func addExercises(_ selectedExercises: [Exercise], to session: WorkoutSession) {
        let existingNames = Set(
            session.exercises.map {
                $0.exerciseName.lowercased()
            }
        )
        
        let newExercises = selectedExercises.filter {
            !existingNames.contains($0.name.lowercased())
        }
        
        guard !newExercises.isEmpty else {
            return
        }
        
        var nextOrder = (session.exercises.map(\.order).max() ?? -1) + 1
        
        for exercise in newExercises {
            let workoutExercise = WorkoutExercise(
                exerciseName: exercise.name,
                order: nextOrder,
                loggingMode: exercise.loggingMode
            )
            
            workoutExercise.session = session
            modelContext.insert(workoutExercise)
            
            let firstSet = WorkoutSet(order: 0)
            firstSet.workoutExercise = workoutExercise
            modelContext.insert(firstSet)
            
            nextOrder += 1
        }
        
        saveChanges()
    }
    
    func saveExerciseOrder(_ exercisesToReorder: [WorkoutExercise]) {
        for (index, exercise) in exercisesToReorder.enumerated() {
            exercise.order = index
        }
        
        saveChanges()
    }
    
    func deleteExercise(_ exercise: WorkoutExercise, from session: WorkoutSession) {
        let remainingExercises = session.exercises.sorted { $0.order < $1.order }.filter {
            $0.persistentModelID != exercise.persistentModelID
        }
        
        for workoutSet in exercise.sets {
            clearDrafts(for: workoutSet)
        }
        modelContext.delete(exercise)
        
        for (index, remainingExercise) in remainingExercises.enumerated() {
            remainingExercise.order = index
        }
        
        saveChanges()
    }
    
    // MARK: - Set Management
    
    func addSet(to exercise: WorkoutExercise) {
        let nextOrder = (exercise.sets.map(\.order).max() ?? -1) + 1
        
        let workoutSet = WorkoutSet(order: nextOrder)
        workoutSet.workoutExercise = exercise
        modelContext.insert(workoutSet)
        
        saveChanges()
    }
    
    func removeSet(
        _ workoutSet: WorkoutSet,
        from exercise: WorkoutExercise
    ) {
        let remainingSets = exercise.sets
            .filter {
                $0.persistentModelID != workoutSet.persistentModelID
            }
            .sorted {
                $0.order < $1.order
            }
        
        guard !remainingSets.isEmpty else {
            return
        }
        
        clearDrafts(for: workoutSet)
        modelContext.delete(workoutSet)
        
        for (index, set) in remainingSets.enumerated() {
            set.order = index
        }
        
        saveChanges()
    }
    
    func toggleCompleted(
        _ workoutSet: WorkoutSet,
        exercise: WorkoutExercise,
        in session: WorkoutSession,
        previousSessions: [WorkoutSession]
    ) -> [PersonalRecordAchievement] {
        var achievements: [PersonalRecordAchievement] = []
        if !workoutSet.isCompleted {
            let hasReps = (workoutSet.reps ?? 0) > 0
            let hasWeight = workoutSet.weight != nil
            guard hasReps && (!exercise.loggingMode.showsWeight || hasWeight) else { return [] }
            achievements = PersonalRecordDetector().newAchievements(
                for: workoutSet,
                exercise: exercise,
                in: session,
                previousSessions: previousSessions
            )
        }
        
        workoutSet.isCompleted.toggle()
        
        let newAchievements = achievements.filter { achievement in
            let key = "\(achievement.exerciseName.lowercased())|\(achievement.kind.rawValue)"
            let previousValue = announcedPersonalRecords[key] ?? 0
            guard achievement.recordValue > previousValue else { return false }
            announcedPersonalRecords[key] = achievement.recordValue
            return true
        }

        workoutSet.isPersonalRecord = workoutSet.isCompleted && !newAchievements.isEmpty
        scheduleSaveChanges()
        return newAchievements
    }
    
    // Renaming the snapshot preserves this workout exercise's existing sets.
    func replaceExercise(_ exercise: WorkoutExercise, with replacement: Exercise) {
        if exercise.exerciseName.caseInsensitiveCompare(replacement.name) != .orderedSame {
            exercise.notes = nil
            exercise.noteEntries = nil
        }
        exercise.exerciseName = replacement.name
        exercise.loggingMode = replacement.loggingMode
        saveChanges()
    }
    
    // MARK: - Persistence
    
    private func saveChanges() {
        pendingSaveTask?.cancel()
        pendingSaveTask = nil
        persistChanges()
    }

    private func scheduleSaveChanges() {
        pendingSaveTask?.cancel()
        pendingSaveTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(500))
            } catch {
                return
            }

            guard !Task.isCancelled, let self else { return }
            self.pendingSaveTask = nil
            self.persistChanges()
        }
    }

    private func persistChanges() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save workout: \(error)")
        }
    }

    /// Saves text edits before the active screen is minimized or finished.
    func flushPendingChanges() {
        saveChanges()
    }

    /// Cancels a queued edit save when discarding deletes the whole session.
    func cancelPendingSave() {
        pendingSaveTask?.cancel()
        pendingSaveTask = nil
    }
    
    // MARK: - Input Bindings
    
    @discardableResult
    func addNote(to exercise: WorkoutExercise, text: String = "") -> UUID {
        let note = WorkoutExerciseNote(text: text)
        exercise.noteEntries = exercise.visibleNotes + [note]
        saveChanges()
        return note.id
    }
    
    func removeNote(_ id: UUID, from exercise: WorkoutExercise) {
        exercise.noteEntries = exercise.visibleNotes.filter { $0.id != id }
        saveChanges()
    }
    
    func noteBinding(for id: UUID, in exercise: WorkoutExercise) -> Binding<String> {
        Binding(
            get: { exercise.visibleNotes.first(where: { $0.id == id })?.text ?? "" },
            set: { value in
                var notes = exercise.visibleNotes
                guard let index = notes.firstIndex(where: { $0.id == id }) else { return }
                notes[index].text = value
                exercise.noteEntries = notes
                self.scheduleSaveChanges()
            }
        )
    }
    
    func weightBinding(
        for workoutSet: WorkoutSet,
        unit: WorkoutWeightUnit
    ) -> Binding<String> {
        
        let id = workoutSet.persistentModelID
        
        return Binding(
            get: {
                if let draft = self.weightDrafts[id], draft.unit == unit {
                    return draft.text
                }
                return workoutSet.weight.map { WorkoutWeightFormatter.string(from: $0, unit: unit) } ?? ""
            },
            set: { newValue in
                self.weightDrafts[id] = (newValue, unit)
                
                let normalizedValue = newValue.replacingOccurrences(
                    of: ",",
                    with: "."
                )
                
                if normalizedValue.isEmpty {
                    workoutSet.weight = nil
                } else if let value = Double(normalizedValue) {
                    workoutSet.weight = unit.storedPounds(from: value)
                }
                self.uncheckIfEmptied(workoutSet)
                self.scheduleSaveChanges()
            }
        )
    }
    
    func repsBinding(
        for workoutSet: WorkoutSet
    ) -> Binding<String> {
        
        let id = workoutSet.persistentModelID
        
        return Binding(
            get: {
                self.repsDrafts[id] ??
                workoutSet.reps.map { String($0) } ?? ""
            },
            set: { newValue in
                self.repsDrafts[id] = newValue
                workoutSet.reps = Int(newValue)
                self.uncheckIfEmptied(workoutSet)
                self.scheduleSaveChanges()
            }
        )
    }
    
    private func clearDrafts(for workoutSet: WorkoutSet) {
        weightDrafts.removeValue(forKey: workoutSet.persistentModelID)
        repsDrafts.removeValue(forKey: workoutSet.persistentModelID)
    }
    
    func selectedExercises(
        in session: WorkoutSession,
        from availableExercises: [Exercise]
    ) -> [Exercise] {
        let existingNames = Set(session.exercises.map { $0.exerciseName.lowercased() })
        return availableExercises.filter { existingNames.contains($0.name.lowercased()) }
    }

    private func uncheckIfEmptied(_ workoutSet: WorkoutSet) {
        let hasCount = (workoutSet.reps ?? 0) > 0
        let needsWeight = workoutSet.workoutExercise?.loggingMode.showsWeight ?? true
        let hasWeight = workoutSet.weight != nil
        let isFilled = hasCount && (!needsWeight || hasWeight)

        if workoutSet.isCompleted && !isFilled {
            workoutSet.isCompleted = false
            workoutSet.isPersonalRecord = false
        }
    }
}
