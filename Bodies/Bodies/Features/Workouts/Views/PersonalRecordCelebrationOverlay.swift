//
//  PersonalRecordCelebrationOverlay.swift
//  Bodies
//
//  Created by Brooks Coleman on 11/30/26.
//

import SwiftUI

struct PersonalRecordCelebrationOverlay: View {
    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds
    @AppStorage(AppPreferences.themeKey)
    private var theme: BodiesTheme = .light

    let celebration: PersonalRecordCelebration
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 9) {
                Image(systemName: "trophy.fill")
                    .font(.headline)
                    .foregroundStyle(theme.accent)
                    .frame(width: 32, height: 32)
                    .background(theme.accent.opacity(0.12), in: Circle())

                Text("NEW PERSONAL RECORD")
                    .font(.caption.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 4)

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 30, height: 30)
                        .background(.quaternary.opacity(0.7), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss personal record")
                .accessibilityHint("Closes this notification.")
            }

            ForEach(celebration.achievements) { achievement in
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(achievement.exerciseName) · \(achievement.kind.rawValue)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(achievement.formattedResult(for: weightUnit))
                        .font(.subheadline.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(theme.accent)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .frame(maxWidth: 360, alignment: .leading)
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(theme.accent.opacity(0.18), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.08), radius: 8, y: 3)
        .padding(.horizontal, 12)
        .accessibilityElement(children: .contain)
    }
}

struct PersonalRecordConfettiBurst: View {
    @AppStorage(AppPreferences.themeKey)
    private var theme: BodiesTheme = .light
    @State private var animationStart: Date?
    @State private var isAnimating = false
    @State private var hasFinished = false

    private var colors: [Color] {
        [theme.accent, .yellow, .orange, theme.accent.opacity(0.55)]
    }

    private let particleCount = 14
    private let duration = 0.6

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !isAnimating)) { timeline in
            let elapsed = animationStart.map { timeline.date.timeIntervalSince($0) } ?? 0
            let progress = hasFinished ? 1 : min(max(elapsed / duration, 0), 1)
            let travelProgress = 1 - pow(1 - progress, 3)
            let opacity = pow(1 - progress, 2)

            Canvas { context, size in
                let spread = max(size.width * 0.42, 30) * travelProgress
                let verticalSpread = max(size.height * 0.34, 12) * travelProgress

                for index in 0..<particleCount {
                    let angle = Double(index) / Double(particleCount) * .pi * 2
                    let x = size.width / 2 + cos(angle) * spread
                    let y = size.height / 2 + sin(angle) * verticalSpread + travelProgress * 5

                    var particleContext = context
                    particleContext.translateBy(x: x, y: y)
                    particleContext.rotate(by: .degrees(Double(index * 31) + progress * 360))
                    particleContext.opacity = opacity
                    particleContext.fill(
                        Path(roundedRect: CGRect(x: -3, y: -5.5, width: 6, height: 11), cornerRadius: 2),
                        with: .color(colors[index % colors.count])
                    )
                }
            }
        }
        .task {
            animationStart = .now
            isAnimating = true
            do {
                try await Task.sleep(for: .seconds(duration))
            } catch {
                return
            }
            hasFinished = true
            isAnimating = false
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
