//
//  WorkoutWeightUnit.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import Foundation

enum WorkoutWeightUnit: String, CaseIterable {
    case pounds = "lb"
    case kilograms = "kg"

    private static let kilogramsPerPound = 0.45359237

    var title: String {
        switch self {
        case .pounds: "Pounds (lb)"
        case .kilograms: "Kilograms (kg)"
        }
    }

    func displayedWeight(fromPounds pounds: Double) -> Double {
        self == .kilograms ? pounds * Self.kilogramsPerPound : pounds
    }

    func storedPounds(from weight: Double) -> Double {
        self == .kilograms ? weight / Self.kilogramsPerPound : weight
    }
}

