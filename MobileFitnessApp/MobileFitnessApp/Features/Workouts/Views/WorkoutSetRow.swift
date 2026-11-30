//
//  WorkoutSetRow.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/5/26.
//

import SwiftUI
import UIKit

struct WorkoutSetRow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var completionPulse = false

    let workoutSet: WorkoutSet
    let loggingMode: ExerciseLoggingMode
    let previousPerformance: String

    @Binding var weightText: String
    @Binding var repsText: String

    let onToggleCompleted: () -> Void

    private var canCompleteSet: Bool {
        let hasReps = (workoutSet.reps ?? 0) > 0
        let hasWeight = workoutSet.weight != nil
        return hasReps && (!loggingMode.showsWeight || hasWeight)
    }

    private var completionAccessibilityHint: String {
        guard !canCompleteSet && !workoutSet.isCompleted else { return "" }
        return loggingMode.showsWeight
            ? "Enter weight and reps before completing this set."
            : "Enter reps or seconds before completing this set."
    }

    var body: some View {
        SetRowLayout(showsWeight: loggingMode.showsWeight) {

            Text("\(workoutSet.order + 1)")
                .font(.subheadline.weight(.medium))
        } previous: {

            Text(previousPerformance)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        } weight: {

            WorkoutNumberField(text: $weightText, keyboard: .decimalPad)
        } reps: {
            WorkoutNumberField(text: $repsText, keyboard: .numberPad)
        } completion: {
            Button {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                let completing = !workoutSet.isCompleted
                onToggleCompleted()
                guard completing else {
                    completionPulse = false
                    return
                }

                if !reduceMotion {
                    withAnimation(.easeOut(duration: 0.12)) {
                        completionPulse = true
                    } completion: {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.65)) {
                            completionPulse = false
                        }
                    }
                }
            } label: {
                Image(
                    systemName: workoutSet.isCompleted
                        ? "checkmark.circle.fill"
                        : "circle"
                )
                .font(.title2)
                .foregroundStyle(
                    workoutSet.isCompleted ? .green : .secondary
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                workoutSet.isCompleted
                    ? "Mark set incomplete"
                    : "Mark set complete"
            )
            .accessibilityHint(completionAccessibilityHint)
            .disabled(!workoutSet.isCompleted && !canCompleteSet)
        }
        .padding(.vertical, 3)
        .scaleEffect(completionPulse ? 1.040 : 1)
        .sensoryFeedback(.impact(weight: .heavy), trigger: workoutSet.isCompleted)
    }

}
