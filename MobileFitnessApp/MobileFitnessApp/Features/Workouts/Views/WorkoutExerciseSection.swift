//
//  WorkoutExerciseSection.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/5/26.
//

import SwiftUI
import SwiftData

struct WorkoutExerciseSection: View {

    let exercise: WorkoutExercise

    let previousNote: String?
    let noteBinding: (UUID) -> Binding<String>
    let onAddNote: (String) -> UUID
    let onRemoveNote: (UUID) -> Void

    @FocusState private var focusedNote: UUID?
    @State private var noteSelection: TextSelection?
    @State private var promotedPreviousNoteID: UUID?
    @GestureState private var quickReorderGestureActive = false
    @State private var showingInfo = false

    let previousPerformance: (Int) -> String

    let weightBinding: (WorkoutSet) -> Binding<String>
    let repsBinding: (WorkoutSet) -> Binding<String>

    let onToggleCompleted: (WorkoutSet) -> [PersonalRecordAchievement]
    let onPersonalRecord: ([PersonalRecordAchievement]) -> Void
    let onRemoveSet: (WorkoutSet) -> Void
    let onAddSet: () -> Void

    var onQuickReorder: (CGPoint) -> Void = { _ in }
    var onQuickReorderEnd: () -> Void = {}
    var onHeaderFrameChange: (CGRect) -> Void = { _ in }

    let onReorderExercises: () -> Void
    let onReplaceExercise: () -> Void
    let onDeleteExercise: () -> Void

    var body: some View {
        Section {

            HStack {
                Text(exercise.exerciseName)
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                    .onGeometryChange(for: CGRect.self) { proxy in
                        proxy.frame(in: .global)
                    } action: { frame in
                        onHeaderFrameChange(frame)
                    }
                    .gesture(
                        LongPressGesture(minimumDuration: 0.35)
                            .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .global))
                            .updating($quickReorderGestureActive) { value, active, _ in
                                if case .second(true, _) = value { active = true }
                            }
                            .onChanged { value in
                                if case .second(true, let drag) = value, let drag {
                                    onQuickReorder(drag.location)
                                }
                            }
                            .onEnded { _ in onQuickReorderEnd() }
                    )

                Button {
                    _ = onAddNote("")
                } label: {
                    Image(systemName: "note.text.badge.plus")
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Add exercise note")
                
                Button {
                    showingInfo = true
                } label: {
                    Image(systemName: "info.circle")
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Exercise info")

                Button {
                    showingInfo = true
                } label: {
                    Image(systemName: "info.circle")
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Exercise info")

                Menu {
                    Button(action: onReorderExercises) {
                        Label(
                            "Reorder Exercises",
                            systemImage: "arrow.up.arrow.down"
                        )
                    }

                    Button(action: onReplaceExercise) {
                        Label(
                            "Replace Exercise",
                            systemImage: "arrow.left.arrow.right"
                        )
                    }

                    Divider()

                    Button(
                        role: .destructive,
                        action: onDeleteExercise
                    ) {
                        Label(
                            "Delete Exercise",
                            systemImage: "trash"
                        )
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .frame(width: 32, height: 32)
                        .contentShape(Rectangle())
                }
            }
            .sheet(isPresented: $showingInfo) {
                ExerciseInfoView(exerciseName: exercise.exerciseName)
            }
            .listRowSeparator(.hidden)
            .themeListRow()
            .id(exercise.persistentModelID)
            .onChange(of: quickReorderGestureActive) { wasActive, active in
                if wasActive && !active { onQuickReorderEnd() }
            }

            if let previousNote,
               !previousNote.isEmpty,
               promotedPreviousNoteID == nil {
                Button {
                    editPreviousNote(previousNote)
                } label: {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "note.text")
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)

                        Text(previousNote)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .buttonStyle(.plain)
                .font(.subheadline)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Edit note from previous workout: \(previousNote)")
                .listRowSeparator(.hidden)
                .themeListRow()
            }

            ForEach(exercise.visibleNotes) { note in
                HStack(alignment: .top) {
                    Image(systemName: "note.text")
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)

                    TextField(
                        "Exercise notes",
                        text: noteBinding(note.id),
                        selection: $noteSelection,
                        axis: .vertical
                    )
                    .focused($focusedNote, equals: note.id)
                }
                .font(.subheadline)
                .listRowSeparator(.hidden)
                .themeListRow()
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        if focusedNote == note.id { focusedNote = nil }
                        onRemoveNote(note.id)
                        if promotedPreviousNoteID == note.id {
                            promotedPreviousNoteID = nil
                        }
                    } label: {
                        Label("Remove Note", systemImage: "trash")
                    }
                }
            }

            SetColumnHeadings(loggingMode: exercise.loggingMode)
                .themeListRow()

            ForEach(
                exercise.sets.sorted { $0.order < $1.order }
            ) { workoutSet in
                WorkoutSetRow(
                    workoutSet: workoutSet,
                    loggingMode: exercise.loggingMode,
                    previousPerformance: previousPerformance(
                        workoutSet.order
                    ),
                    weightText: weightBinding(workoutSet),
                    repsText: repsBinding(workoutSet),
                    onToggleCompleted: {
                        onToggleCompleted(workoutSet)
                    },
                    onPersonalRecord: onPersonalRecord
                )
                .themeListRow()
                .swipeActions(
                    edge: .trailing,
                    allowsFullSwipe: false
                ) {
                    if exercise.sets.count > 1 {
                        Button(role: .destructive) {
                            onRemoveSet(workoutSet)
                        } label: {
                            Label("Remove", systemImage: "trash")
                        }
                    }
                }
            }

            Button(action: onAddSet) {
                Label("Add Set", systemImage: "plus")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(.quaternary.opacity(0.5))
            )
            .listRowSeparator(.hidden)
            .themeListRow()
        }
    }

    private func editPreviousNote(_ text: String) {
        let noteID = onAddNote(text)
        promotedPreviousNoteID = noteID

        Task { @MainActor in
            await Task.yield()
            focusedNote = noteID
            noteSelection = TextSelection(range: text.startIndex..<text.endIndex)
        }
    }
}
