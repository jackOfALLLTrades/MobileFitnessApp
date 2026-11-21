//
//  WorkoutReorderOverlay.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI
import SwiftData

/// A separate canvas: the held row follows the finger while neighboring rows animate into slots.
struct WorkoutReorderOverlay: View {
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let reorder: WorkoutReorderViewModel

    var body: some View {
        GeometryReader { geometry in
            let viewport = geometry.frame(in: .global)
            ZStack(alignment: .topLeading) {
                theme.background
                ForEach(Array(reorder.exercises.enumerated()), id: \.element.persistentModelID) { index, exercise in
                    row(exercise, floating: false)
                        .opacity(exercise.persistentModelID == reorder.draggedID ? 0 : 1)
                        .position(x: geometry.size.width / 2,
                                  y: reorder.listOriginY + CGFloat(index) * reorder.rowSpacing - viewport.minY)
                        .animation(reduceMotion ? nil : .interactiveSpring(response: 0.24, dampingFraction: 0.86),
                                   value: reorder.exercises.map(\.persistentModelID))
                }
                if let exercise = reorder.exercises.first(where: { $0.persistentModelID == reorder.draggedID }) {
                    row(exercise, floating: true)
                        .position(x: geometry.size.width / 2, y: reorder.floatingCenterY - viewport.minY)
                        .zIndex(1)
                }
            }
            .clipped()
            .task {
                while !Task.isCancelled && reorder.isActive {
                    do { try await Task.sleep(for: .milliseconds(16)) }
                    catch { return }
                    reorder.autoScroll(in: viewport)
                }
            }
        }
        .background {
            theme.background.ignoresSafeArea()
        }
        // The original header retains the gesture until release, even though it is visually covered.
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func row(_ exercise: WorkoutExercise, floating: Bool) -> some View {
        HStack {
            Text(exercise.exerciseName)
                .font(.headline)
                .lineLimit(1)
            Spacer()
            Image(systemName: "line.3.horizontal")
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 20)
        .scaleEffect(floating && !reduceMotion ? 1.025 : 1)
        .shadow(color: .black.opacity(floating ? 0.18 : 0), radius: 10, y: 4)
    }
}
