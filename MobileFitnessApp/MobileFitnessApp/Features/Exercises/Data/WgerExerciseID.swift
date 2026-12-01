//
//  WgerExerciseID.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/29/26.
//

import Foundation

enum WgerExerciseIDs {
    
    static func id(for exerciseName: String) -> Int? {
        ids[exerciseName]
    }

    private static let ids: [String: Int] = [
        "Bench Press": 73,
        "Incline Bench Press": 538,
        "Dumbbell Bench Press": 1676,
        "Chest Fly": 926,
        "Cable Crossover": 1689,
        "Push-Up": 1675,
        "Weighted Push-Up": 1902,
        "Incline Push-Up": 1675,
        "Incline Dumbbell Bench Press": 1276,
        "Dumbbell Fly": 238,
        "Cable Chest Press": 1656,
        "Banded Chest Press": 1675,
        "Barbell Row": 1698,
        "Lat Pulldown": 1697,
        "Pull-Up": 475,
        "Weighted Pull-Up": 475,
        "Seated Cable Row": 1117,
        "Deadlift": 184,
        "Chin-Up": 154,
        "Weighted Chin-Up": 154,
        "Inverted Row": 1198,
        "Single-Arm Dumbbell Row": 81,
        "Straight-Arm Cable Pulldown": 1726,
        "Banded Row": 1117,
        "Banded Lat Pulldown": 1697,
        "Overhead Press": 566,
        "Lateral Raise": 348,
        "Front Raise": 256,
        "Reverse Fly": 1709,
        "Dumbbell Shoulder Press": 567,
        "Cable Lateral Raise": 1730,
        "Cable Face Pull": 222,
        "Banded Pull-Apart": 1709,
        "Bicep Curl": 92,
        "Hammer Curl": 272,
        "Preacher Curl": 465,
        "Incline Dumbbell Curl": 204,
        "Cable Bicep Curl": 95,
        "Banded Bicep Curl": 92,
        "Tricep Pushdown": 805,
        "Skull Crusher": 246,
        "Overhead Tricep Extension": 1519,
        "Dip": 194,
        "Weighted Dip": 194,
        "Close-Grip Push-Up": 1675,
        "Cable Overhead Tricep Extension": 1513,
        "Dumbbell Tricep Kickback": 655,
        "Banded Tricep Pushdown": 805,
        "Squat": 615,
        "Leg Press": 371,
        "Leg Extension": 369,
        "Leg Curl": 364,
        "Romanian Deadlift": 1750,
        "Lunge": 984,
        "Calf Raise": 622,
        "Bodyweight Squat": 1312,
        "Glute Bridge": 265,
        "Weighted Glute Bridge": 294,
        "Goblet Squat": 203,
        "Dumbbell Romanian Deadlift": 1652,
        "Dumbbell Bulgarian Split Squat": 1366,
        "Dumbbell Step-Up": 981,
        "Cable Pull-Through": 1751,
        "Banded Lateral Walk": 1514,
        "Russian Twist": 1193,
        "Side Plank": 1321,
        "Plank": 458,
        "Crunch": 167,
        "Weighted Crunch": 167,
        "Hanging Leg Raise": 283,
        "Reverse Crunch": 1772,
        "Lying Leg Raise": 377,
        "Dead Bug": 178,
        "Cable Crunch": 173,
        "Cable Pallof Press": 1194,
        "Banded Pallof Press": 1194,
    ]
}
