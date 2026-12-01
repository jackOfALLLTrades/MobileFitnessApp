//
//  ExerciseMuscleMap.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/30/26.
//

import Foundation

enum BodyMuscle: String, CaseIterable {
    
    case chest
    case shoulders
    case biceps
    case brachialis
    case serratus
    case abs
    case obliques
    case quads
    case triceps
    case traps
    case lats
    case lowerBack
    case glutes
    case hamstrings
    case calves
    case soleus
    
    var displayName: String {
        switch self {
        case .chest: return "Chest"
        case .shoulders: return "Front Shoulders"
        case .biceps: return "Biceps"
        case .brachialis: return "Brachialis"
        case .serratus: return "Serratus"
        case .abs: return "Abs"
        case .obliques: return "Obliques"
        case .quads: return "Quads"
        case .triceps: return "Triceps"
        case .traps: return "Traps"
        case .lats: return "Lats"
        case .lowerBack: return "Lower Back"
        case .glutes: return "Glutes"
        case .hamstrings: return "Hamstrings"
        case .calves: return "Calves"
        case .soleus: return "Soleus"
        }
    }
    
    var isFront: Bool {
        switch self {
        case .chest, .shoulders, .biceps, .brachialis, .serratus, .abs, .obliques, .quads:
            return true
        case .triceps, .traps, .lats, .lowerBack, .glutes, .hamstrings, .calves, .soleus:
            return false
        }
    }
    
    var wgerID: Int {
        switch self {
        case .biceps: return 1
        case .shoulders: return 2
        case .serratus: return 3
        case .chest: return 4
        case .triceps: return 5
        case .abs: return 6
        case .calves: return 7
        case .glutes: return 8
        case .traps: return 9
        case .quads: return 10
        case .hamstrings: return 11
        case .lats: return 12
        case .brachialis: return 13
        case .obliques: return 14
        case .soleus: return 15
        case .lowerBack: return 16
        }
    }
}

struct ExerciseMuscles {
    let primary: [BodyMuscle]
    let secondary: [BodyMuscle]
}

enum ExerciseMuscleMap {
    
    static func muscles(for exerciseName: String) -> ExerciseMuscles? {
        map[exerciseName]
    }
    
    private static let map: [String: ExerciseMuscles] = [
        "Bench Press": ExerciseMuscles(primary: [.chest], secondary: [.shoulders, .triceps]),
        "Incline Bench Press": ExerciseMuscles(primary: [.chest], secondary: [.shoulders, .triceps]),
        "Dumbbell Bench Press": ExerciseMuscles(primary: [.chest], secondary: [.shoulders, .triceps]),
        "Chest Fly": ExerciseMuscles(primary: [.chest], secondary: [.shoulders]),
        "Cable Crossover": ExerciseMuscles(primary: [.chest], secondary: [.shoulders]),
        "Push-Up": ExerciseMuscles(primary: [.chest], secondary: [.shoulders, .triceps, .abs, .serratus]),
        "Weighted Push-Up": ExerciseMuscles(primary: [.chest], secondary: [.shoulders, .triceps, .abs, .serratus]),
        "Incline Push-Up": ExerciseMuscles(primary: [.chest], secondary: [.shoulders, .triceps, .abs, .serratus]),
        "Incline Dumbbell Bench Press": ExerciseMuscles(primary: [.chest], secondary: [.shoulders, .triceps]),
        "Dumbbell Fly": ExerciseMuscles(primary: [.chest], secondary: [.shoulders]),
        "Cable Chest Press": ExerciseMuscles(primary: [.chest], secondary: [.shoulders, .triceps]),
        "Banded Chest Press": ExerciseMuscles(primary: [.chest], secondary: [.shoulders, .triceps]),
        "Barbell Row": ExerciseMuscles(primary: [.lats], secondary: [.traps, .biceps, .lowerBack]),
        "Lat Pulldown": ExerciseMuscles(primary: [.lats], secondary: [.biceps, .traps]),
        "Pull-Up": ExerciseMuscles(primary: [.lats], secondary: [.biceps, .brachialis, .traps]),
        "Weighted Pull-Up": ExerciseMuscles(primary: [.lats], secondary: [.biceps, .brachialis, .traps]),
        "Seated Cable Row": ExerciseMuscles(primary: [.lats], secondary: [.traps, .biceps]),
        "Deadlift": ExerciseMuscles(primary: [.hamstrings, .glutes, .lowerBack], secondary: [.quads, .traps, .lats]),
        "Chin-Up": ExerciseMuscles(primary: [.lats, .biceps], secondary: [.brachialis, .traps]),
        "Weighted Chin-Up": ExerciseMuscles(primary: [.lats, .biceps], secondary: [.brachialis, .traps]),
        "Inverted Row": ExerciseMuscles(primary: [.lats], secondary: [.biceps, .traps]),
        "Single-Arm Dumbbell Row": ExerciseMuscles(primary: [.lats], secondary: [.biceps, .traps]),
        "Straight-Arm Cable Pulldown": ExerciseMuscles(primary: [.lats], secondary: [.triceps]),
        "Banded Row": ExerciseMuscles(primary: [.lats], secondary: [.traps, .biceps]),
        "Banded Lat Pulldown": ExerciseMuscles(primary: [.lats], secondary: [.biceps, .traps]),
        "Overhead Press": ExerciseMuscles(primary: [.shoulders], secondary: [.triceps, .traps]),
        "Lateral Raise": ExerciseMuscles(primary: [.shoulders], secondary: [.traps]),
        "Front Raise": ExerciseMuscles(primary: [.shoulders], secondary: [.chest]),
        "Reverse Fly": ExerciseMuscles(primary: [.traps], secondary: [.shoulders]),
        "Dumbbell Shoulder Press": ExerciseMuscles(primary: [.shoulders], secondary: [.triceps]),
        "Cable Lateral Raise": ExerciseMuscles(primary: [.shoulders], secondary: [.traps]),
        "Cable Face Pull": ExerciseMuscles(primary: [.traps], secondary: [.shoulders]),
        "Banded Pull-Apart": ExerciseMuscles(primary: [.traps], secondary: [.shoulders]),
        "Bicep Curl": ExerciseMuscles(primary: [.biceps], secondary: [.brachialis]),
        "Hammer Curl": ExerciseMuscles(primary: [.brachialis, .biceps], secondary: []),
        "Preacher Curl": ExerciseMuscles(primary: [.biceps], secondary: [.brachialis]),
        "Incline Dumbbell Curl": ExerciseMuscles(primary: [.biceps], secondary: [.brachialis]),
        "Cable Bicep Curl": ExerciseMuscles(primary: [.biceps], secondary: [.brachialis]),
        "Banded Bicep Curl": ExerciseMuscles(primary: [.biceps], secondary: [.brachialis]),
        "Tricep Pushdown": ExerciseMuscles(primary: [.triceps], secondary: []),
        "Skull Crusher": ExerciseMuscles(primary: [.triceps], secondary: []),
        "Overhead Tricep Extension": ExerciseMuscles(primary: [.triceps], secondary: []),
        "Dip": ExerciseMuscles(primary: [.chest, .triceps], secondary: [.shoulders]),
        "Weighted Dip": ExerciseMuscles(primary: [.chest, .triceps], secondary: [.shoulders]),
        "Close-Grip Push-Up": ExerciseMuscles(primary: [.triceps, .chest], secondary: [.shoulders]),
        "Cable Overhead Tricep Extension": ExerciseMuscles(primary: [.triceps], secondary: []),
        "Dumbbell Tricep Kickback": ExerciseMuscles(primary: [.triceps], secondary: []),
        "Banded Tricep Pushdown": ExerciseMuscles(primary: [.triceps], secondary: []),
        "Squat": ExerciseMuscles(primary: [.quads, .glutes], secondary: [.hamstrings, .lowerBack]),
        "Leg Press": ExerciseMuscles(primary: [.quads, .glutes], secondary: [.hamstrings, .calves]),
        "Leg Extension": ExerciseMuscles(primary: [.quads], secondary: []),
        "Leg Curl": ExerciseMuscles(primary: [.hamstrings], secondary: [.calves]),
        "Romanian Deadlift": ExerciseMuscles(primary: [.hamstrings, .glutes], secondary: [.lowerBack]),
        "Lunge": ExerciseMuscles(primary: [.quads, .glutes], secondary: [.hamstrings, .calves]),
        "Calf Raise": ExerciseMuscles(primary: [.calves], secondary: [.soleus]),
        "Bodyweight Squat": ExerciseMuscles(primary: [.quads, .glutes], secondary: [.hamstrings, .calves]),
        "Glute Bridge": ExerciseMuscles(primary: [.glutes], secondary: [.hamstrings]),
        "Weighted Glute Bridge": ExerciseMuscles(primary: [.glutes], secondary: [.hamstrings]),
        "Goblet Squat": ExerciseMuscles(primary: [.quads, .glutes], secondary: [.hamstrings, .abs]),
        "Dumbbell Romanian Deadlift": ExerciseMuscles(primary: [.hamstrings, .glutes], secondary: [.lowerBack]),
        "Dumbbell Bulgarian Split Squat": ExerciseMuscles(primary: [.quads, .glutes], secondary: [.hamstrings]),
        "Dumbbell Step-Up": ExerciseMuscles(primary: [.quads, .glutes], secondary: [.hamstrings, .calves]),
        "Cable Pull-Through": ExerciseMuscles(primary: [.glutes], secondary: [.hamstrings, .lowerBack]),
        "Banded Lateral Walk": ExerciseMuscles(primary: [.glutes], secondary: []),
        "Russian Twist": ExerciseMuscles(primary: [.obliques], secondary: [.abs]),
        "Side Plank": ExerciseMuscles(primary: [.obliques], secondary: [.abs, .shoulders]),
        "Plank": ExerciseMuscles(primary: [.abs], secondary: [.obliques, .shoulders]),
        "Crunch": ExerciseMuscles(primary: [.abs], secondary: [.obliques]),
        "Weighted Crunch": ExerciseMuscles(primary: [.abs], secondary: [.obliques]),
        "Hanging Leg Raise": ExerciseMuscles(primary: [.abs], secondary: [.obliques]),
        "Reverse Crunch": ExerciseMuscles(primary: [.abs], secondary: [.obliques]),
        "Lying Leg Raise": ExerciseMuscles(primary: [.abs], secondary: [.obliques]),
        "Dead Bug": ExerciseMuscles(primary: [.abs], secondary: [.obliques]),
        "Cable Crunch": ExerciseMuscles(primary: [.abs], secondary: [.obliques]),
        "Cable Pallof Press": ExerciseMuscles(primary: [.obliques, .abs], secondary: [.shoulders]),
        "Banded Pallof Press": ExerciseMuscles(primary: [.obliques, .abs], secondary: [.shoulders]),
    ]
}
