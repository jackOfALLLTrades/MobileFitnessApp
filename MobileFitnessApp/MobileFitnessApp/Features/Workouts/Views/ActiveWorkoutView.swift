//
//  ActiveWorkoutView.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/5/26.
//

import SwiftUI
import SwiftData
import UIKit

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    let session: WorkoutSession

    var body: some View {
        ActiveWorkoutContent(session: session, modelContext: modelContext)
    }
}

private struct ActiveWorkoutContent: View {

    // MARK: - Dependencies

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var workoutSessionManager: WorkoutSessionManager

    @Query(sort: \WorkoutSession.startDate, order: .reverse)
    private var workoutSessions: [WorkoutSession]

    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds

    @AppStorage(AppPreferences.autoSaveRoutineSetsKey)
    private var autoSaveRoutineSets = true

    @Query(sort: \Exercise.name)
    private var availableExercises: [Exercise]

    let session: WorkoutSession

    // MARK: - Presentation State

    @State private var quickReorder = WorkoutQuickReorderState()
    @State private var restoreExerciseID: PersistentIdentifier?
    @State private var restoreExerciseAnchor: UnitPoint = .top
    @State private var workoutViewport: CGRect = .zero
    @State private var exerciseHeaderFrames: [PersistentIdentifier: CGRect] = [:]
    @State private var showsCompactTimer = false
    @State private var showingFinishConfirmation = false
    @State private var showingFinishError = false
    @State private var showingDiscardConfirmation = false
    @State private var showingExerciseSelection = false
    @State private var showingReplacementSelection = false
    @State private var showingReorderExercises = false
    @State private var showingDeleteExerciseConfirmation = false
    @State private var showingReplacementUnavailable = false
    @State private var showingSettings = false

    @State private var selectedExercises: [Exercise] = []
    @State private var exercisesToReorder: [WorkoutExercise] = []

    @State private var exerciseBeingReplaced: WorkoutExercise?
    @State private var exerciseBeingDeleted: WorkoutExercise?
    @State private var replacementTargetID: PersistentIdentifier?

    // MARK: - Editing State

    @State private var workoutEditor: ActiveWorkoutViewModel

    // MARK: - Initialization

    init(session: WorkoutSession, modelContext: ModelContext) {
        self.session = session
        _workoutEditor = State(initialValue: ActiveWorkoutViewModel(modelContext: modelContext))
    }

    // MARK: - Derived Values

    private var orderedExercises: [WorkoutExercise] {
        session.exercises.sorted { $0.order < $1.order }
    }

    // MARK: - Content

    var body: some View {
        navigationContent
        // MARK: - Exercise Selection

        .sheet(
            isPresented: $showingExerciseSelection,
            onDismiss: addSelectedExercises
        ) {
            NavigationStack {
                ExerciseSelectionView(
                    selectedExercises: $selectedExercises
                )
            }
        }

        // MARK: - Exercise Reordering

        .sheet(
            isPresented: $showingReorderExercises,
            onDismiss: saveExerciseOrder
        ) {
            NavigationStack {
                ReorderExercisesView(
                    exercises: $exercisesToReorder,
                    exerciseName: { $0.exerciseName }
                )
            }
        }

        // MARK: - Exercise Replacement

        .sheet(
            isPresented: $showingReplacementSelection,
            onDismiss: {
                selectedExercises = []
                exerciseBeingReplaced = nil
                replacementTargetID = nil
            }
        ) {
            NavigationStack {
                if let replacementTargetID {
                    ExerciseSelectionView(
                        selectedExercises: $selectedExercises,
                        replacementTargetID: replacementTargetID,
                        onReplace: { replacement in
                            if let exerciseBeingReplaced {
                                workoutEditor.replaceExercise(
                                    exerciseBeingReplaced,
                                    with: replacement
                                )
                            }
                        }
                    )
                }
            }
        }

        .navigationDestination(isPresented: $showingSettings) {
            SettingsView()
        }

        // MARK: - Confirmation Dialogs

        .confirmationDialog(
            "Finish Workout?",
            isPresented: $showingFinishConfirmation,
            titleVisibility: .visible
        ) {
            if routineToUpdate != nil {
                Button("Update Routine") {
                    finishWorkout(updateRoutine: true)
                }
                Button("Finish Without Updating") {
                    finishWorkout()
                }
            } else {
                Button("Finish Workout") {
                    finishWorkout()
                }
            }

            Button("Keep Working", role: .cancel) {}
        } message: {
            if let routine = routineToUpdate {
                Text("Save this workout to history and update the exercise lineup in \(routine.name)?")
            } else {
                Text("Your workout will be saved to your history.")
            }
        }

        .confirmationDialog(
            "Discard Workout?",
            isPresented: $showingDiscardConfirmation,
            titleVisibility: .visible
        ) {
            Button("Discard Workout", role: .destructive) {
                discardWorkout()
            }

            Button("Keep Working", role: .cancel) {}
        } message: {
            Text("This will permanently delete your current workout and all its logged sets.")
        }

        .confirmationDialog(
            "Delete Exercise?",
            isPresented: $showingDeleteExerciseConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Exercise", role: .destructive) {
                if let exercise = exerciseBeingDeleted {
                    workoutEditor.deleteExercise(exercise, from: session)
                }

                exerciseBeingDeleted = nil
            }

            Button("Cancel", role: .cancel) {
                exerciseBeingDeleted = nil
            }
        } message: {
            Text("This will remove the exercise and all of its sets from this workout.")
        }

        // MARK: - Alerts

        .alert("Couldn’t Finish Workout", isPresented: $showingFinishError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Please try again.")
        }

        .alert(
            "Exercise Unavailable",
            isPresented: $showingReplacementUnavailable
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This exercise could not be found in your exercise library, so it cannot be replaced.")
        }
    }

    // MARK: - Workout List and Scroll State

    private var workoutList: some View {
        List {
            Section {
                WorkoutHeaderView(startDate: session.startDate, exerciseCount: orderedExercises.count)
                    .listRowSeparator(.hidden)
                    .themeListRow()
            }
            ForEach(orderedExercises) { exercise in
                exerciseSection(for: exercise)
            }
            Section {
                Text("Sets can be removed by swiping left.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .themeListRow()
            }
            WorkoutActionsView(
                onAddExercise: prepareExerciseSelection,
                onSettings: { showingSettings = true },
                onDiscard: { showingDiscardConfirmation = true }
            )
        }
    }

    private func exerciseSection(for exercise: WorkoutExercise) -> WorkoutExerciseSection {
        WorkoutExerciseSection(
            exercise: exercise,
            previousNote: exercise.visibleNotes.first?.text.isEmpty == true
                ? previousNotes(for: exercise) : nil,
            noteBinding: { workoutEditor.noteBinding(for: $0, in: exercise) },
            onAddNote: { workoutEditor.addNote(to: exercise) },
            onRemoveNote: { workoutEditor.removeNote($0, from: exercise) },
            previousPerformance: { setOrder in
                PreviousPerformanceLookup().previousPerformance(
                    for: exercise,
                    setOrder: setOrder,
                    before: session,
                    in: workoutSessions,
                    weightUnit: weightUnit
                )
            },
            weightBinding: { workoutSet in
                workoutEditor.weightBinding(for: workoutSet, unit: weightUnit)
            },
            repsBinding: { workoutSet in
                workoutEditor.repsBinding(for: workoutSet)
            },
            onToggleCompleted: { workoutSet in
                workoutEditor.toggleCompleted(workoutSet)
            },
            onRemoveSet: { workoutSet in
                workoutEditor.removeSet(workoutSet, from: exercise)
            },
            onAddSet: {
                workoutEditor.addSet(to: exercise)
            },
            onQuickReorder: { location in
                updateQuickReorder(exercise, at: location)
            },
            onQuickReorderEnd: finishQuickReorder,
            onHeaderFrameChange: { frame in
                exerciseHeaderFrames[exercise.persistentModelID] = frame
            },
            onReorderExercises: {
                prepareExerciseReordering()
            },
            onReplaceExercise: {
                prepareExerciseReplacement(for: exercise)
            },
            onDeleteExercise: {
                exerciseBeingDeleted = exercise
                showingDeleteExerciseConfirmation = true
            }
        )
    }

    private func scrollableContent(using scrollProxy: ScrollViewProxy) -> some View {
        workoutList
        .onGeometryChange(for: CGRect.self) { geometry in
            geometry.frame(in: .global)
        } action: { frame in
            workoutViewport = frame
        }
        .task(id: restoreExerciseID) {
            guard let exerciseID = restoreExerciseID else { return }
            // Commit and restore the underlying list while the opaque overlay still covers it.
            await Task.yield()
            guard !Task.isCancelled else { return }
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                scrollProxy.scrollTo(exerciseID, anchor: restoreExerciseAnchor)
            }
            do { try await Task.sleep(for: .milliseconds(200)) }
            catch { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.14)) {
                quickReorder.isDismissing = true
            } completion: {
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    quickReorder.clear()
                    restoreExerciseID = nil
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: quickReorder.hapticEvent)
        .scrollDismissesKeyboard(.interactively)
        .onScrollGeometryChange(for: Int.self) { geometry in
            let offset = geometry.contentOffset.y + geometry.contentInsets.top
            // Separate thresholds prevent flickering near the header boundary.
            return offset > 140 ? 1 : (offset < 40 ? -1 : 0)
        } action: { _, region in
            guard region != 0, !quickReorder.isActive else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                showsCompactTimer = region == 1
            }
        }
        .background(WorkoutKeyboardDismissal())
        .themeBackground()
    }

    private var navigationContent: some View {
        ScrollViewReader { scrollProxy in
            scrollableContent(using: scrollProxy)
        }
        .overlay {
            if quickReorder.isActive {
                WorkoutQuickReorderOverlay(reorder: quickReorder)
                    .opacity(quickReorder.isDismissing ? 0 : 1)
            }
        }
        .navigationTitle(showsCompactTimer || quickReorder.isActive ? "" : session.name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            if !showsCompactTimer && !quickReorder.isActive {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: minimizeWorkout) {
                        Image(systemName: "chevron.down")
                            .font(.headline)
                    }
                    .accessibilityLabel("Minimize workout")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Finish") { showingFinishConfirmation = true }
                        .fontWeight(.semibold)
                }
            }
        }
        .toolbarBackground(showsCompactTimer || quickReorder.isActive ? .hidden : .automatic, for: .navigationBar)
        .overlay(alignment: .top) {
            ActiveWorkoutNavigationHeader(
                session: session,
                onMinimize: minimizeWorkout,
                onFinish: { showingFinishConfirmation = true }
            )
            .padding(.horizontal, 12)
            .offset(y: -44)
            .opacity(showsCompactTimer && !quickReorder.isActive ? 1 : 0)
            .allowsHitTesting(showsCompactTimer && !quickReorder.isActive)
            .accessibilityHidden(!showsCompactTimer || quickReorder.isActive)
        }
    }

    // MARK: - Exercise Management

    private func updateQuickReorder(_ exercise: WorkoutExercise, at location: CGPoint) {
        if !quickReorder.isActive {
            guard let header = exerciseHeaderFrames[exercise.persistentModelID] else { return }
            let fraction = (header.minY - workoutViewport.minY) / max(1, workoutViewport.height - header.height)
            restoreExerciseAnchor = UnitPoint(x: 0.5, y: min(1, max(0, fraction)))
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil
            )
            quickReorder.begin(exercise, exercises: orderedExercises, header: header, at: location)
        } else {
            quickReorder.move(to: location)
        }
    }

    private func finishQuickReorder() {
        guard let exerciseID = quickReorder.draggedID, !quickReorder.isSettling else { return }
        let headerY = quickReorder.floatingCenterY - 22
        restoreExerciseAnchor = UnitPoint(
            x: 0.5,
            y: min(1, max(0, (headerY - workoutViewport.minY) / max(1, workoutViewport.height - 44)))
        )
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) {
            quickReorder.settle()
        }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            workoutEditor.saveExerciseOrder(quickReorder.exercises)
            restoreExerciseID = exerciseID
        }
    }

    private func prepareExerciseSelection() {
        selectedExercises = workoutEditor.selectedExercises(
            in: session, from: availableExercises
        )

        showingExerciseSelection = true
    }

    private func addSelectedExercises() {
        workoutEditor.addExercises(selectedExercises, to: session)
        selectedExercises = []
    }

    private func prepareExerciseReordering() {
        exercisesToReorder = orderedExercises
        showingReorderExercises = true
    }

    private func saveExerciseOrder() {
        workoutEditor.saveExerciseOrder(exercisesToReorder)
    }

    private func prepareExerciseReplacement(
        for exercise: WorkoutExercise
    ) {
        guard let targetExercise = availableExercises.first(
            where: {
                $0.name.caseInsensitiveCompare(
                    exercise.exerciseName
                ) == .orderedSame
            }
        ) else {
            showingReplacementUnavailable = true
            return
        }

        selectedExercises = workoutEditor.selectedExercises(
            in: session, from: availableExercises
        )

        exerciseBeingReplaced = exercise
        replacementTargetID = targetExercise.persistentModelID
        showingReplacementSelection = true
    }

    // MARK: - Workout Actions

    private func minimizeWorkout() {
        workoutSessionManager.minimizeSession()
        dismiss()
    }

    private func previousNotes(for exercise: WorkoutExercise) -> String? {
        PreviousPerformanceLookup().previousNotes(
            for: exercise,
            before: session,
            in: workoutSessions
        )
    }

    private var routineToUpdate: Routine? {
        WorkoutSessionService(modelContext: modelContext)
            .routineToUpdate(for: session, catalog: availableExercises)
    }

    private func finishWorkout(updateRoutine: Bool = false) {
        do {
            try workoutSessionManager.finishWorkout(
                session,
                in: modelContext,
                updateRoutine: updateRoutine,
                autoSaveRoutineSets: autoSaveRoutineSets
            )
            dismiss()
        } catch {
            showingFinishError = true
            print("Failed to finish workout: \(error)")
        }
    }

    private func discardWorkout() {
        do {
            try workoutSessionManager.discardWorkout(session, in: modelContext)
            dismiss()
        } catch {
            print("Failed to discard workout: \(error)")
        }
    }

}

#Preview {
    NavigationStack {
        ActiveWorkoutView(
            session: WorkoutSession(name: "Chest Day")
        )
    }
    .environmentObject(WorkoutSessionManager())
    .modelContainer(for: [
        Exercise.self,
        WorkoutSession.self,
        WorkoutExercise.self,
        WorkoutSet.self
    ])
}
