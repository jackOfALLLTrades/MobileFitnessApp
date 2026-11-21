//
//  WorkoutWeightFormatter.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/5/26.
//

import Foundation

enum WorkoutWeightFormatter {
    static func string(from pounds: Double, unit: WorkoutWeightUnit = .pounds) -> String {
        unit.displayedWeight(fromPounds: pounds).formatted(
            .number.precision(.fractionLength(0...2)).grouping(.never)
        )
    }
}
