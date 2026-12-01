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
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    @State private var completionPulse = false
    @State private var personalRecordPulse = false
    @State private var confettiBurstID: UUID?

    let workoutSet: WorkoutSet
    let loggingMode: ExerciseLoggingMode
    let previousPerformance: String

    @Binding var weightText: String
    @Binding var repsText: String

    let onToggleCompleted: () -> [PersonalRecordAchievement]
    let onPersonalRecord: ([PersonalRecordAchievement]) -> Void

    private var rowScale: CGFloat {
        personalRecordPulse ? 1.08 : (completionPulse ? 1.040 : 1)
    }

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
                .frame(width: 30)
                .overlay(alignment: .trailing) {
                    if workoutSet.isPersonalRecord == true {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(theme.accent)
                            .offset(x: 17)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(
                    workoutSet.isPersonalRecord == true
                        ? "Set \(workoutSet.order + 1), personal record"
                        : "Set \(workoutSet.order + 1)"
                )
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
                let achievements = onToggleCompleted()
                guard completing else {
                    completionPulse = false
                    return
                }

                if !reduceMotion, !achievements.isEmpty {
                    let burstID = UUID()
                    confettiBurstID = burstID
                    Task { @MainActor in
                        do {
                            try await Task.sleep(for: .seconds(1.1))
                        } catch {
                            return
                        }
                        if confettiBurstID == burstID {
                            confettiBurstID = nil
                        }
                    }
                    onPersonalRecord(achievements)
                    withAnimation(.easeOut(duration: 0.12)) {
                        personalRecordPulse = true
                    } completion: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.62)) {
                            personalRecordPulse = false
                        }
                    }
                } else if !achievements.isEmpty {
                    onPersonalRecord(achievements)
                }

                if !reduceMotion && achievements.isEmpty {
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
        .scaleEffect(rowScale)
        .overlay {
            if let confettiBurstID {
                PersonalRecordConfettiBurst()
                    .id(confettiBurstID)
            }
        }
        .onDisappear {
            confettiBurstID = nil
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: workoutSet.isCompleted)
    }

}
