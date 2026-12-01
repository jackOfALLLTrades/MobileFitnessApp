//
//  ActiveWorkoutBanner.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI

/// Keeps workout controls outside the list with a banner treatment after scrolling.
struct ActiveWorkoutBanner: View {
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    let session: WorkoutSession
    let onMinimize: () -> Void
    let onFinish: () -> Void

    private var completionPercentage: Int {
        let sets = session.exercises.flatMap(\.sets)
        guard !sets.isEmpty else { return 0 }
        return Int((Double(sets.filter(\.isCompleted).count) / Double(sets.count) * 100).rounded())
    }

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onMinimize) {
                Image(systemName: "chevron.down")
                    .font(.headline)
                    .foregroundStyle(theme.accent)
                    .frame(width: 36, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Minimize workout")

            VStack(alignment: .leading, spacing: 4) {
                Text(session.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Group {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(WorkoutDurationFormatter.string(since: session.startDate, now: context.date)
                             + " · \(completionPercentage)% complete")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer(minLength: 0)
            Button("Finish", action: onFinish)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.accent)
                .tint(theme.accent)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 60)
        .background {
            Group {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(theme.background.opacity(0.30))
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(.white.opacity(0.15), lineWidth: 1)
                    }
                    .shadow(color: .black.opacity(0.08), radius: 8, y: 3)
            }
        }
    }
}
