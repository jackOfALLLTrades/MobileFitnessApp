//
//  MusclesThisWeekView.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/30/26.
//

import SwiftUI
import SwiftData

struct MuscleSetCount: Identifiable {
    let muscle: BodyMuscle
    let sets: Int

    var id: String { muscle.rawValue }
}

struct MusclesThisWeekView: View {

    @Query(filter: #Predicate<WorkoutSession> { $0.isCompleted == true })
    private var sessions: [WorkoutSession]

    @AppStorage(AppPreferences.themeKey)
    private var theme: BodiesTheme = .light

    var body: some View {
        if muscleCounts.isEmpty {
            Text("Finish a workout this week to see which muscles you worked.")
                .foregroundStyle(.secondary)
        } else {
            VStack(spacing: 10) {
                ForEach(muscleCounts) { item in
                    muscleRow(item)
                }
            }
            .padding(.vertical, 6)
        }
    }

    private func muscleRow(_ item: MuscleSetCount) -> some View {
        let mostSets = muscleCounts.first?.sets ?? 1
        let fraction = CGFloat(item.sets) / CGFloat(mostSets)

        return HStack(spacing: 10) {
            Text(item.muscle.displayName)
                .font(.subheadline)
                .frame(width: 100, alignment: .leading)

            GeometryReader { proxy in
                Capsule()
                    .fill(theme.accent)
                    .frame(width: max(proxy.size.width * fraction, 6))
            }
            .frame(height: 10)

            Text(item.sets == 1 ? "1 set" : "\(item.sets) sets")
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .frame(width: 48, alignment: .trailing)
        }
    }

    private var muscleCounts: [MuscleSetCount] {
        var counts: [BodyMuscle: Int] = [:]

        for session in sessions {
            if !Calendar.current.isDate(session.startDate, equalTo: Date(), toGranularity: .weekOfYear) {
                continue
            }

            for exercise in session.exercises {
                guard let muscles = ExerciseMuscleMap.muscles(for: exercise.exerciseName) else {
                    continue
                }

                var checkedSets = 0
                for workoutSet in exercise.sets where workoutSet.isCompleted {
                    checkedSets += 1
                }

                for muscle in muscles.primary {
                    counts[muscle, default: 0] += checkedSets
                }
            }
        }

        var result: [MuscleSetCount] = []
        for (muscle, sets) in counts where sets > 0 {
            result.append(MuscleSetCount(muscle: muscle, sets: sets))
        }

        return result.sorted { $0.sets > $1.sets }
    }
}
