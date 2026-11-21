//
//  WorkoutQuickReorderOverlay.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI
import SwiftData
import Observation

/// Draft order and drag geometry, independent of the workout list's layout and persistence.
@MainActor
@Observable
final class WorkoutQuickReorderState {
    private(set) var hapticEvent = 0
    private(set) var exercises: [WorkoutExercise] = []
    private(set) var draggedID: PersistentIdentifier?
    private(set) var isSettling = false
    var isDismissing = false
    private(set) var pointer = CGPoint.zero
    private(set) var listOriginY: CGFloat = 0
    private var grabOffsetY: CGFloat = 0
    let rowSpacing: CGFloat = 64

    var isActive: Bool { draggedID != nil }
    var floatingCenterY: CGFloat { pointer.y - grabOffsetY }

    func begin(_ exercise: WorkoutExercise, exercises: [WorkoutExercise], header: CGRect, at point: CGPoint) {
        guard let index = exercises.firstIndex(where: { $0.persistentModelID == exercise.persistentModelID }) else { return }
        isSettling = false
        isDismissing = false
        self.exercises = exercises
        pointer = point
        grabOffsetY = point.y - header.midY
        listOriginY = header.midY - CGFloat(index) * rowSpacing
        draggedID = exercise.persistentModelID
        hapticEvent &+= 1
    }

    func move(to point: CGPoint) {
        guard !isSettling else { return }
        pointer = point
        updateOrder()
    }

    /// Shift the compact list at screen edges so long routines remain reachable.
    func autoScroll(in viewport: CGRect) {
        guard isActive, !isSettling, !viewport.isEmpty else { return }
        let edge: CGFloat = 70
        let lastIndex = CGFloat(max(0, exercises.count - 1))
        if pointer.y < viewport.minY + edge {
            listOriginY = min(viewport.minY + rowSpacing / 2, listOriginY + 5)
        } else if pointer.y > viewport.maxY - edge {
            listOriginY = max(viewport.maxY - rowSpacing / 2 - lastIndex * rowSpacing, listOriginY - 5)
        }
        updateOrder()
    }

    private func updateOrder() {
        guard !exercises.isEmpty,
              let source = exercises.firstIndex(where: { $0.persistentModelID == draggedID }) else { return }
        let target = min(exercises.count - 1, max(0, Int(((floatingCenterY - listOriginY) / rowSpacing).rounded())))
        guard source != target else { return }
        let exercise = exercises.remove(at: source)
        exercises.insert(exercise, at: target)
        hapticEvent &+= 1
    }

    func settle() {
        guard !isSettling,
              let index = exercises.firstIndex(where: { $0.persistentModelID == draggedID }) else { return }
        isSettling = true
        hapticEvent &+= 1
        pointer.y = listOriginY + CGFloat(index) * rowSpacing + grabOffsetY
    }

    func clear() {
        draggedID = nil
        exercises = []
        isSettling = false
        isDismissing = false
    }
}

/// A separate canvas: the held row follows the finger while neighboring rows animate into slots.
struct WorkoutQuickReorderOverlay: View {
    @AppStorage(AppPreferences.themeKey) private var theme: BodiesTheme = .light
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let reorder: WorkoutQuickReorderState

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
