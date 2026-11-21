//
//  WorkoutSetRow.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/5/26.
//

import SwiftUI
import UIKit

struct WorkoutSetRow: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var completionPulse = false

    let workoutSet: WorkoutSet
    let loggingMode: ExerciseLoggingMode
    let previousPerformance: String

    @Binding var weightText: String
    @Binding var repsText: String

    let onToggleCompleted: () -> Void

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

            setInput($weightText, keyboard: .decimalPad)
        } reps: {
            setInput($repsText, keyboard: .numberPad)
        } completion: {
            Button {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                let completing = !workoutSet.isCompleted
                onToggleCompleted()
                if completing && !reduceMotion {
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
        }
        .padding(.vertical, 3)
        .scaleEffect(completionPulse ? 1.015 : 1)
        .sensoryFeedback(.impact(weight: .light), trigger: workoutSet.isCompleted)
    }

    @ViewBuilder
    private func setInput(_ text: Binding<String>, keyboard: UIKeyboardType) -> some View {
        let field = WorkoutNumberField(text: text, keyboard: keyboard)
            .frame(minHeight: 32)

        if colorScheme == .dark {
            field
                .textFieldStyle(.plain)
                .padding(.horizontal, 6)
                .padding(.vertical, 6)
                .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
        } else {
            field
                .padding(.horizontal, 6)
                .background(Color(uiColor: .tertiarySystemFill), in: RoundedRectangle(cornerRadius: 6))
        }
    }
}
