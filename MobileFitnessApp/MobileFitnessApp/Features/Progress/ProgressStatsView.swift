//
//  ProgressStatsView.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/30/26.
//

import SwiftUI
import SwiftData

struct ProgressStatsView: View {

    @Query(filter: #Predicate<WorkoutSession> { $0.isCompleted == true })
    private var sessions: [WorkoutSession]

    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            statCard(value: "\(workoutsThisWeek)", label: "Workouts This Week")
            statCard(value: timeText, label: "Time This Week")
            statCard(value: "\(weekStreak)", label: "Week Streak")

            statCard(value: "\(setsThisWeek)", label: "Sets This Week")
            statCard(value: "\(volumeText) \(weightUnit.rawValue)", label: "Volume This Week")
            statCard(value: "\(prsThisMonth)", label: "PRs This Month")
        }
        .padding(.vertical, 4)
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - This week

    private var thisWeeksSessions: [WorkoutSession] {
        var result: [WorkoutSession] = []
        for session in sessions {
            if Calendar.current.isDate(session.startDate, equalTo: Date(), toGranularity: .weekOfYear) {
                result.append(session)
            }
        }
        return result
    }

    private var workoutsThisWeek: Int {
        thisWeeksSessions.count
    }

    private var timeText: String {
        var totalSeconds = 0.0
        for session in thisWeeksSessions {
            if let endDate = session.endDate {
                totalSeconds += endDate.timeIntervalSince(session.startDate)
            }
        }

        if totalSeconds < 60 {
            return "0m"
        }
        return Duration.seconds(Int64(totalSeconds))
            .formatted(.units(allowed: [.hours, .minutes], width: .narrow))
    }

    private var setsThisWeek: Int {
        var count = 0
        for session in thisWeeksSessions {
            for exercise in session.exercises {
                for workoutSet in exercise.sets where workoutSet.isCompleted {
                    count += 1
                }
            }
        }
        return count
    }

    private var volumeThisWeek: Double {
        var total = 0.0
        for session in thisWeeksSessions {
            for exercise in session.exercises where exercise.loggingMode.showsWeight {
                for workoutSet in exercise.sets where workoutSet.isCompleted {
                    total += (workoutSet.weight ?? 0) * Double(workoutSet.reps ?? 0)
                }
            }
        }
        return weightUnit.displayedWeight(fromPounds: total)
    }

    private var volumeText: String {
        Int(volumeThisWeek.rounded()).formatted()
    }

    // MARK: - Streak

    private var weekStreak: Int {
        let calendar = Calendar.current

        guard var weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start else {
            return 0
        }

        if workoutsThisWeek == 0 {
            weekStart = calendar.date(byAdding: .weekOfYear, value: -1, to: weekStart) ?? weekStart
        }

        var streak = 0
        while hasWorkout(inWeekOf: weekStart) {
            streak += 1
            guard let previousWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: weekStart) else {
                break
            }
            weekStart = previousWeek
        }
        return streak
    }

    private func hasWorkout(inWeekOf date: Date) -> Bool {
        for session in sessions {
            if Calendar.current.isDate(session.startDate, equalTo: date, toGranularity: .weekOfYear) {
                return true
            }
        }
        return false
    }

    // MARK: - PRs

    private var prsThisMonth: Int {
        let detector = PersonalRecordDetector()
        var count = 0

        for session in sessions {
            if Calendar.current.isDate(session.startDate, equalTo: Date(), toGranularity: .month) {
                let records = detector.achievements(forCompletedSession: session, previousSessions: sessions)
                count += records.count
            }
        }
        return count
    }
}
