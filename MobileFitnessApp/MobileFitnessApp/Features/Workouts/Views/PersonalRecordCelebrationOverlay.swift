//
//  PersonalRecordCelebrationOverlay.swift
//  MobileFitnessApp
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

                Text("NEW PERSONAL RECORD")
                    .font(.caption.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 4)

                Button(action: onDismiss) {
                    Text("Dismiss")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss personal record")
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
                .strokeBorder(theme.accent.opacity(0.28), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.18), radius: 14, y: 6)
        .padding(.horizontal, 12)
        .accessibilityElement(children: .contain)
    }
}

struct PersonalRecordConfettiBurst: View {
    @AppStorage(AppPreferences.themeKey)
    private var theme: BodiesTheme = .light
    @State private var hasBurst = false

    private var colors: [Color] {
        [theme.accent, .yellow, .orange, theme.accent.opacity(0.55)]
    }

    var body: some View {
        GeometryReader { geometry in
            ForEach(0..<22, id: \.self) { index in
                let column = index % 11
                let row = index / 11
                let horizontalOffset = hasBurst
                    ? (CGFloat(column) / 10 - 0.5) * geometry.size.width * 0.88
                    : 0
                let verticalOffset = hasBurst
                    ? CGFloat(row == 0 ? -1 : 1) * CGFloat(7 + (column % 4) * 4)
                    : 0

                RoundedRectangle(cornerRadius: 2)
                    .fill(colors[index % colors.count])
                    .frame(width: 6, height: 11)
                    .rotationEffect(.degrees(hasBurst ? Double(index * 31) : 0))
                    .position(
                        x: geometry.size.width / 2 + horizontalOffset,
                        y: geometry.size.height / 2 + verticalOffset
                    )
                    .opacity(hasBurst ? 0 : 1)
                    .animation(
                        .easeOut(duration: 0.85).delay(Double(index % 5) * 0.025),
                        value: hasBurst
                    )
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.15)) {
                    hasBurst = true
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
