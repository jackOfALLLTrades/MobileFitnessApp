//
//  WorkoutDetailView.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/7/26.
//

import SwiftUI
import SwiftData

struct WorkoutDetailView: View {
    @Environment(\.tabBottomScrollMargin) private var tabBottomScrollMargin

    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds

    let session: WorkoutSession
    
    private var exercises: [WorkoutExercise] {
        session.exercises
            .sorted {$0.order < $1.order }
            .filter { !completedSets(for: $0).isEmpty || !notes(for: $0).isEmpty }
    }
    
    var body: some View {
        List {
            Section {
                LabeledContent(
                    "Date",
                    value: session.startDate.formatted(date: .long, time: .shortened)
                )
                
                if let endDate = session.endDate {
                    LabeledContent(
                        "Duration",
                        value: WorkoutDurationFormatter.string(since: session.startDate, now: endDate)
                    )
                }
            }
            .themeListRow()
            
            if !exercises.contains(where: { !completedSets(for: $0).isEmpty }) {
                Section {
                    Text("No sets were checked off in this workout.")
                        .foregroundStyle(.secondary)
                }
                .themeListRow()
            }
            
            ForEach(exercises) { exercise in
                Section(exercise.exerciseName) {
                    ForEach(notes(for: exercise)) { note in
                        Label {
                            Text(note.text)
                        } icon: {
                            Image(systemName: "note.text")
                                .accessibilityHidden(true)
                        }
                    }

                    ForEach(
                        Array(completedSets(for: exercise).enumerated()),
                        id: \.element.persistentModelID
                    ) { index, workoutSet in
                        HStack {
                            Text("Set \(index + 1)")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(setText(workoutSet, for: exercise))
                                .monospacedDigit()
                        }
                    }
                }
                .themeListRow()
            }
        }
        .contentMargins(.bottom, tabBottomScrollMargin, for: .scrollContent)
        .themeBackground()
        .navigationTitle(session.name)
        .themedBackButton()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    WorkoutSummaryView(session: session)
                } label: {
                    Label("Summary", systemImage: "chart.bar.xaxis")
                }
            }
        }
    }
    
    private func notes(for exercise: WorkoutExercise) -> [WorkoutExerciseNote] {
        exercise.visibleNotes.filter {
            !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private func completedSets(for exercise: WorkoutExercise) -> [WorkoutSet] {
        exercise.sets
            .filter(\.isCompleted)
            .sorted { $0.order < $1.order }
    }
    
    private func setText(_ workoutSet: WorkoutSet, for exercise: WorkoutExercise) -> String {
        let reps = workoutSet.reps.map(String.init) ?? "-"
        
        if !exercise.loggingMode.showsWeight {
            return exercise.loggingMode == .timed ? "\(reps) sec" : "\(reps) reps"
        }
        
        let weight = workoutSet.weight.map { WorkoutWeightFormatter.string(from: $0, unit: weightUnit) } ?? "-"
        return "\(weight) \(weightUnit.rawValue) x \(reps)"
    }
}

