//
//  ActiveWorkoutView.swift
//  Bodies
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

    @AppStorage(AppPreferences.autoSaveRoutineSetsKey)
    private var autoSaveRoutineSets = true

    @Query(sort: \Exercise.name)
    private var availableExercises: [Exercise]

    let session: WorkoutSession

    // MARK: - Presentation State

    @State private var reorderViewModel = WorkoutReorderViewModel()
    @State private var pendingScrollExerciseID: PersistentIdentifier?
    @State private var pendingScrollAnchor: UnitPoint = .top
    @State private var workoutViewport: CGRect = .zero
    @State private var exerciseHeaderFrames: [PersistentIdentifier: CGRect] = [:]
    @State private var showsScrolledBanner = false
    @State private var showingFinishConfirmation = false
    @State private var showingFinishError = false
    @State private var showingDiscardConfirmation = false
    @State private var showingExerciseSelection = false
    @State private var showingReplacementSelection = false
    @State private var showingReorderExercises = false
    @State private var showingDeleteExerciseConfirmation = false
    @State private var showingReplacementUnavailable = false
    @State private var showingSettings = false
    @State private var personalRecordCelebration: PersonalRecordCelebration?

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

    // MARK: - Workout Content and Scroll Restoration

    private var workoutList: some View {
        ActiveWorkoutList(
            session: session,
            editor: workoutEditor,
            workoutSessions: workoutSessions,
            onAddExercise: prepareExerciseSelection,
            onSettings: { showingSettings = true },
            onDiscard: { showingDiscardConfirmation = true },
            onReorderExercises: prepareExerciseReordering,
            onReplaceExercise: prepareExerciseReplacement,
            onDeleteExercise: { exercise in
                exerciseBeingDeleted = exercise
                showingDeleteExerciseConfirmation = true
            },
            onQuickReorder: { exercise, location in
                updateQuickReorder(exercise, at: location)
            },
            onQuickReorderEnd: finishQuickReorder,
            onHeaderFrameChange: { id, frame in exerciseHeaderFrames[id] = frame },
            onPersonalRecord: { achievements in
                withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                    personalRecordCelebration = PersonalRecordCelebration(achievements: achievements)
                }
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
            .task(id: pendingScrollExerciseID) {
                guard let exerciseID = pendingScrollExerciseID else { return }
                // Commit and restore the underlying list while the opaque overlay still covers it.
                await Task.yield()
                guard !Task.isCancelled else { return }
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    scrollProxy.scrollTo(exerciseID, anchor: pendingScrollAnchor)
                }
                do { try await Task.sleep(for: .milliseconds(200)) }
                catch { return }
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.14)) {
                    reorderViewModel.isDismissing = true
                } completion: {
                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    withTransaction(transaction) {
                        reorderViewModel.clear()
                        pendingScrollExerciseID = nil
                    }
                }
            }
            .sensoryFeedback(.impact(weight: .light), trigger: reorderViewModel.hapticEvent)
            .scrollDismissesKeyboard(.interactively)
            .onScrollGeometryChange(for: Int.self) { geometry in
                let offset = geometry.contentOffset.y + geometry.contentInsets.top
                // Separate thresholds prevent flickering near the header boundary.
                return offset > 140 ? 1 : (offset < 40 ? -1 : 0)
            } action: { _, region in
                guard region != 0, !reorderViewModel.isActive else { return }
                withAnimation(.easeInOut(duration: 0.2)) {
                    showsScrolledBanner = region == 1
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
            if reorderViewModel.isActive {
                WorkoutReorderOverlay(reorder: reorderViewModel)
                    .opacity(reorderViewModel.isDismissing ? 0 : 1)
            }
        }
        .overlay(alignment: .top) {
            if let personalRecordCelebration {
                PersonalRecordCelebrationOverlay(celebration: personalRecordCelebration) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                        self.personalRecordCelebration = nil
                    }
                }
                .id(personalRecordCelebration.id)
                .padding(.top, 76)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .modifier(ActiveWorkoutNavigation(
            session: session,
            showsScrolledBanner: showsScrolledBanner,
            isReordering: reorderViewModel.isActive,
            onMinimize: minimizeWorkout,
            onFinish: { showingFinishConfirmation = true }
        ))
    }

    // MARK: - Exercise Management

    private func updateQuickReorder(_ exercise: WorkoutExercise, at location: CGPoint) {
        if !reorderViewModel.isActive {
            guard let header = exerciseHeaderFrames[exercise.persistentModelID] else { return }
            let fraction = (header.minY - workoutViewport.minY) / max(1, workoutViewport.height - header.height)
            pendingScrollAnchor = UnitPoint(x: 0.5, y: min(1, max(0, fraction)))
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil
            )
            reorderViewModel.begin(exercise, exercises: orderedExercises, header: header, at: location)
        } else {
            reorderViewModel.move(to: location)
        }
    }

    private func finishQuickReorder() {
        guard let exerciseID = reorderViewModel.draggedID, !reorderViewModel.isSettling else { return }
        let headerY = reorderViewModel.floatingCenterY - 22
        pendingScrollAnchor = UnitPoint(
            x: 0.5,
            y: min(1, max(0, (headerY - workoutViewport.minY) / max(1, workoutViewport.height - 44)))
        )
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) {
            reorderViewModel.settle()
        }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            workoutEditor.saveExerciseOrder(reorderViewModel.exercises)
            pendingScrollExerciseID = exerciseID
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
        // The view's @Query can lag behind catalog seeding on first use.
        ExerciseCatalog.seed(into: modelContext)
        let catalog = (try? modelContext.fetch(
            FetchDescriptor<Exercise>(sortBy: [SortDescriptor(\.name)])
        )) ?? availableExercises

        guard let targetExercise = catalog.first(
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
            in: session, from: catalog
        )

        exerciseBeingReplaced = exercise
        replacementTargetID = targetExercise.persistentModelID
        showingReplacementSelection = true
    }

    // MARK: - Workout Actions

    private func minimizeWorkout() {
        workoutEditor.flushPendingChanges()
        workoutSessionManager.minimizeSession()
        dismiss()
    }

    private var routineToUpdate: Routine? {
        WorkoutSessionService(modelContext: modelContext)
            .routineToUpdate(for: session, catalog: availableExercises)
    }

    private func finishWorkout(updateRoutine: Bool = false) {
        do {
            workoutEditor.flushPendingChanges()
            try workoutSessionManager.finishWorkout(
                session,
                in: modelContext,
                updateRoutine: updateRoutine,
                autoSaveRoutineSets: autoSaveRoutineSets
            )
        } catch {
            showingFinishError = true
            print("Failed to finish workout: \(error)")
        }
    }

    private func discardWorkout() {
        do {
            try workoutSessionManager.discardWorkout(session, in: modelContext)
            workoutEditor.cancelPendingSave()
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
