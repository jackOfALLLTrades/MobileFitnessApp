//
//  WorkoutSummaryView.swift
//  Bodies
//
//  Created by Brooks Coleman on 11/30/26.
//

import SwiftUI
import SwiftData
import UIKit
import Charts

private struct ConditionalThemedBackButton: ViewModifier {
    let isEnabled: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if isEnabled {
            content.themedBackButton()
        } else {
            content
        }
    }
}

private struct SummaryMuscleGroup: Identifiable {
    let name: String
    let completedSets: Int

    var id: String { name }
}

private struct WorkoutSummaryMetrics {
    let completedExercises: Int
    let completedSets: Int
    let weightedVolume: Double
    let duration: String
    let muscleGroups: [SummaryMuscleGroup]
    let personalRecords: [PersonalRecordAchievement]
}

private struct WorkoutShareItem: Identifiable {
    let id = UUID()
    let image: UIImage
}

struct WorkoutSummaryView: View {
    @Environment(\.tabBottomScrollMargin) private var tabBottomScrollMargin
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds

    @Query(sort: \Exercise.name) private var catalog: [Exercise]
    @Query(
        filter: #Predicate<WorkoutSession> { $0.isCompleted },
        sort: \WorkoutSession.startDate
    )
    private var completedSessions: [WorkoutSession]

    @State private var shareItem: WorkoutShareItem?

    let session: WorkoutSession
    var onDone: (() -> Void)? = nil

    private var metrics: WorkoutSummaryMetrics {
        let exercisesWithSets = session.exercises.filter { exercise in
            exercise.sets.contains(where: \.isCompleted)
        }
        let completedSetCount = session.exercises
            .flatMap(\.sets)
            .filter(\.isCompleted)
            .count

        var muscleSetCounts: [String: Int] = [:]
        var muscleGroupByExercise: [String: String] = [:]
        for exercise in catalog where muscleGroupByExercise[exercise.name.lowercased()] == nil {
            muscleGroupByExercise[exercise.name.lowercased()] = exercise.muscleGroup
        }

        for exercise in session.exercises {
            let setCount = exercise.sets.filter(\.isCompleted).count
            guard setCount > 0 else { continue }
            let group = muscleGroupByExercise[exercise.exerciseName.lowercased()] ?? "Other"
            muscleSetCounts[group, default: 0] += setCount
        }

        let previousSessions = completedSessions.filter {
            $0.persistentModelID != session.persistentModelID
                && $0.startDate < session.startDate
        }
        let records = PersonalRecordDetector().achievements(
            forCompletedSession: session,
            previousSessions: previousSessions
        )

        let duration = WorkoutDurationFormatter.string(
            since: session.startDate,
            now: session.endDate ?? session.startDate
        )

        return WorkoutSummaryMetrics(
            completedExercises: exercisesWithSets.count,
            completedSets: completedSetCount,
            weightedVolume: PersonalRecordDetector().completedWeightedVolume(in: session),
            duration: duration,
            muscleGroups: muscleSetCounts.keys.sorted().map {
                SummaryMuscleGroup(name: $0, completedSets: muscleSetCounts[$0] ?? 0)
            },
            personalRecords: records
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                WorkoutSummaryCard(
                    session: session,
                    metrics: metrics,
                    weightUnit: weightUnit,
                    theme: theme
                )

                Button(action: shareSummary) {
                    HStack(spacing: 10) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(theme.accent)
                        Text("Share Workout")
                            .foregroundStyle(.primary)
                    }
                    .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                    .background(theme.surface, in: RoundedRectangle(cornerRadius: 16))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(theme.accent.opacity(0.18), lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: 500)
            .padding()
            .frame(maxWidth: .infinity)
        }
        .contentMargins(.bottom, tabBottomScrollMargin, for: .scrollContent)
        .themeBackground()
        .navigationTitle("Workout Summary")
        .navigationBarTitleDisplayMode(.inline)
        .modifier(ConditionalThemedBackButton(isEnabled: onDone == nil))
        .toolbar {
            if let onDone {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: onDone)
                }
            }
        }
        .sheet(item: $shareItem) { item in
            WorkoutShareSheet(image: item.image)
        }
    }

    private func shareSummary() {
        let card = WorkoutSummaryCard(
            session: session,
            metrics: metrics,
            weightUnit: weightUnit,
            theme: theme
        )
        .frame(width: 360)
        .environment(\.colorScheme, theme.colorScheme)
        .background(theme.background)

        let renderer = ImageRenderer(content: card)
        renderer.proposedSize = ProposedViewSize(width: 360, height: nil)
        renderer.scale = 3
        renderer.isOpaque = true

        guard let image = renderer.uiImage else { return }
        shareItem = WorkoutShareItem(image: image)
    }
}

private struct WorkoutSummaryCard: View {
    let session: WorkoutSession
    let metrics: WorkoutSummaryMetrics
    let weightUnit: WorkoutWeightUnit
    let theme: BodiesTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 8) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(theme.accent)
                Text("BODIES")
                    .font(.subheadline.weight(.heavy))
                    .tracking(2)
                Spacer()
                Text(session.startDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(session.name)
                    .font(.largeTitle.bold())
                    .lineLimit(2)
                Text("WORKOUT COMPLETE")
                    .font(.caption.weight(.bold))
                    .tracking(1.5)
                    .foregroundStyle(theme.accent)
            }

            HStack(spacing: 0) {
                SummaryStat(value: metrics.duration, label: "DURATION")
                Divider().frame(height: 38)
                SummaryStat(value: "\(metrics.completedExercises)", label: "EXERCISES")
                Divider().frame(height: 38)
                SummaryStat(value: "\(metrics.completedSets)", label: "SETS")
            }
            .padding(.vertical, 14)
            .background(theme.background.opacity(0.65), in: RoundedRectangle(cornerRadius: 14))

            HStack {
                SummaryStat(
                    value: "\(WorkoutWeightFormatter.string(from: metrics.weightedVolume, unit: weightUnit)) \(weightUnit.rawValue)",
                    label: "WEIGHTED VOLUME"
                )
                Text("Weight x Reps")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .background(theme.background.opacity(0.65), in: RoundedRectangle(cornerRadius: 14))

            if !metrics.personalRecords.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Label("PERSONAL RECORDS", systemImage: "trophy.fill")
                        .font(.caption.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(theme.accent)

                    ForEach(metrics.personalRecords) { record in
                        HStack {
                            Text("\(record.exerciseName) · \(record.kind.rawValue)")
                            Spacer()
                            Text(record.formattedResult(for: weightUnit))
                                .fontWeight(.semibold)
                                .monospacedDigit()
                        }
                        .font(.subheadline)
                    }
                }
            }

            if !metrics.muscleGroups.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("MUSCLE DISTRIBUTION")
                        .font(.caption.weight(.bold))
                        .tracking(1)
                        .foregroundStyle(.secondary)

                    Chart(metrics.muscleGroups) { group in
                        BarMark(
                            x: .value("Completed sets", group.completedSets),
                            y: .value("Muscle group", group.name)
                        )
                        .foregroundStyle(theme.accent)
                        .cornerRadius(5)
                        .annotation(position: .trailing) {
                            Text("\(group.completedSets)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .chartXAxis(.hidden)
                    .frame(height: max(90, CGFloat(metrics.muscleGroups.count) * 32))

                    Text("Counted by completed sets and each exercise’s primary muscle group.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("Complete sets to see the muscle distribution.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack {
                Spacer()
                Text("BUILD. BODIES. BETTER.")
                    .font(.caption2.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
        .padding(24)
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(theme.accent.opacity(0.18), lineWidth: 1)
        }
    }
}

private struct SummaryStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 5) {
            Text(value)
                .font(.headline.weight(.bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.system(size: 9, weight: .bold))
                .tracking(0.7)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct WorkoutShareSheet: UIViewControllerRepresentable {
    let image: UIImage

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )
        if let popover = controller.popoverPresentationController {
            popover.sourceView = controller.view
            popover.sourceRect = CGRect(
                x: controller.view.bounds.midX,
                y: controller.view.bounds.midY,
                width: 0,
                height: 0
            )
        }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
