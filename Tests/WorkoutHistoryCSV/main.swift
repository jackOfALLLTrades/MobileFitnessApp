//
//  main.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import Foundation

let set = ArchivedWorkout.Exercise.Set(order: 0, weight: 175.5, reps: 5, completed: true)
let exercise = ArchivedWorkout.Exercise(order: 0, name: "Bench, \"Pause\" 💪", loggingMode: "Weight and Reps", notes: ["Line one\nLine two, \"quoted\"", ""], sets: [set, .init(order: 1, weight: nil, reps: nil, completed: false)])
let workout = ArchivedWorkout(name: "Chest, Day", start: Date(timeIntervalSince1970: 1700000000), end: Date(timeIntervalSince1970: 1700003600), exercises: [exercise, .init(order: 1, name: "Plank", loggingMode: "Seconds", notes: [], sets: [])])
let empty = ArchivedWorkout(name: "Empty", start: workout.start, end: nil, exercises: [])
let original = [workout, empty]
let csv = try WorkoutHistoryCSV.encode(original)
let restored = try WorkoutHistoryCSV.decode(csv)
assert(restored == original)
let bomRestored = try WorkoutHistoryCSV.decode("\u{FEFF}" + csv)
assert(bomRestored == original)
let reencoded = try WorkoutHistoryCSV.encode(restored)
assert(reencoded == csv)
let emptyRestored = try WorkoutHistoryCSV.decode(WorkoutHistoryCSV.encode([]))
assert(emptyRestored.isEmpty)
let header = WorkoutHistoryCSV.columns.joined(separator: ",") + "\n"
let row = "1,w1,Test,2026-11-21T12:00:00.000Z,,0,Bench,Weight and Reps,[],0,135,5,true\n"
for invalid in [header + row + row, csv.replacingOccurrences(of: ",true", with: ",invalid"), csv.replacingOccurrences(of: "175.5", with: "nan"), csv.replacingOccurrences(of: "Weight and Reps", with: "Unknown Mode"), csv.replacingOccurrences(of: "2023-11-14", with: "invalid-date"), "bad,header", csv + "\"unfinished"] {
 do { _ = try WorkoutHistoryCSV.decode(invalid); fatalError("Invalid input accepted") }
 catch is WorkoutHistoryCSV.InvalidFile { }
}
print("PASS: CSV round-trip, quotes, commas, emoji, multiline notes, blank values, empty exercises/workouts, BOM, deterministic encoding, invalid header/weight/completion/quoting rejection")
