//
//  ArchivedWorkout.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import Foundation

/// A portable snapshot, independent of SwiftData identifiers and the exercise library.
struct ArchivedWorkout: Equatable {
    struct Exercise: Equatable {
        struct Set: Equatable {
            var order: Int
            var weight: Double?
            var reps: Int?
            var completed: Bool
        }
        var order: Int
        var name: String
        var loggingMode: String
        var notes: [String]
        var sets: [Set]
    }
    var name: String
    var start: Date
    var end: Date?
    var exercises: [Exercise]
}

