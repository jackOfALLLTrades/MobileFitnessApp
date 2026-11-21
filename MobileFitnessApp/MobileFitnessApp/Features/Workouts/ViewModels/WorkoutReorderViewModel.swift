//
//  WorkoutReorderViewModel.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import Foundation
import CoreGraphics
import SwiftData
import Observation

/// Draft order and drag geometry, independent of the workout list's layout and persistence.
@MainActor
@Observable
final class WorkoutReorderViewModel {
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

