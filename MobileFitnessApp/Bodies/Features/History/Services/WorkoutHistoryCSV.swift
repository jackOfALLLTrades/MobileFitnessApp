//
//  WorkoutHistoryCSV.swift
//  Bodies
//
//  Created by Brooks Coleman on 11/21/26.
//

import Foundation

/// Versioned Bodies CSV. Empty workouts/exercises have rows too, so a backup loses no records.
enum WorkoutHistoryCSV {
    static let columns = ["version", "workout_id", "workout_name", "start_date", "end_date",
                          "exercise_order", "exercise_name", "logging_mode", "notes_json",
                          "set_order", "weight_lb", "reps_or_seconds", "set_completed"]

    struct InvalidFile: LocalizedError {
        let reason: String
        var errorDescription: String? { "Couldn’t import Bodies CSV: \(reason)" }
    }

    // MARK: - Encoding

    static func encode(_ workouts: [ArchivedWorkout]) throws -> String {
        var rows = [columns]
        for (index, workout) in workouts.enumerated() {
            let base = ["1", "workout-\(index)", workout.name, dateString(workout.start), workout.end.map(dateString) ?? ""]
            if workout.exercises.isEmpty {
                rows.append(base + Array(repeating: "", count: 8))
            }
            for exercise in workout.exercises.sorted(by: { $0.order < $1.order }) {
                let notes = String(decoding: try JSONEncoder().encode(exercise.notes), as: UTF8.self)
                let exerciseFields = [String(exercise.order), exercise.name, exercise.loggingMode, notes]
                if exercise.sets.isEmpty { rows.append(base + exerciseFields + Array(repeating: "", count: 4)) }
                for set in exercise.sets.sorted(by: { $0.order < $1.order }) {
                    rows.append(base + exerciseFields + [String(set.order), set.weight.map { String($0) } ?? "",
                                                        set.reps.map { String($0) } ?? "", set.completed ? "true" : "false"])
                }
            }
        }
        return rows.map { $0.map(escape).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }

    nonisolated private static func escape(_ value: String) -> String {
        if value.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" || $0 == "\r" }) {
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return value
    }

    nonisolated private static func dateString(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: date)
    }

    // MARK: - Validation and Decoding

    static func decode(_ text: String) throws -> [ArchivedWorkout] {
        let rows = try parse(text)
        guard rows.first == columns else { throw InvalidFile(reason: "the header does not match a Bodies history export.") }
        var workouts: [ArchivedWorkout] = []
        var indices: [String: Int] = [:]
        for (line, row) in rows.dropFirst().enumerated() {
            guard row.count == columns.count, row[0] == "1", !row[1].isEmpty else {
                throw InvalidFile(reason: "invalid columns or version in record \(line + 2).")
            }
            guard let start = parseDate(row[3]), row[4].isEmpty || parseDate(row[4]) != nil else {
                throw InvalidFile(reason: "invalid workout date in record \(line + 2).")
            }
            let end = row[4].isEmpty ? nil : parseDate(row[4])
            guard end == nil || end! >= start else { throw InvalidFile(reason: "a workout ends before it starts.") }
            let index: Int
            if let existing = indices[row[1]] {
                index = existing
                guard workouts[index].name == row[2], workouts[index].start == start, workouts[index].end == end else {
                    throw InvalidFile(reason: "conflicting workout details.")
                }
            } else {
                index = workouts.count
                indices[row[1]] = index
                workouts.append(ArchivedWorkout(name: row[2], start: start, end: end, exercises: []))
            }
            if row[5].isEmpty {
                guard row[5...].allSatisfy(\.isEmpty), workouts[index].exercises.isEmpty else {
                    throw InvalidFile(reason: "invalid empty workout record.")
                }
                continue
            }
            let exerciseOrder = try nonnegativeInteger(row[5])
            guard ["Weight and Reps", "Reps Only", "Seconds"].contains(row[7]),
                  let notesData = row[8].data(using: .utf8),
                  let notes = try? JSONDecoder().decode([String].self, from: notesData) else {
                throw InvalidFile(reason: "invalid exercise mode or notes.")
            }
            let exerciseIndex: Int
            if let existing = workouts[index].exercises.firstIndex(where: { $0.order == exerciseOrder }) {
                exerciseIndex = existing
                let exercise = workouts[index].exercises[existing]
                guard exercise.name == row[6], exercise.loggingMode == row[7], exercise.notes == notes else {
                    throw InvalidFile(reason: "conflicting exercise details.")
                }
            } else {
                exerciseIndex = workouts[index].exercises.count
                workouts[index].exercises.append(.init(order: exerciseOrder, name: row[6], loggingMode: row[7], notes: notes, sets: []))
            }
            if row[9].isEmpty {
                guard row[9...].allSatisfy(\.isEmpty) else { throw InvalidFile(reason: "invalid empty set record.") }
                continue
            }
            let order = try nonnegativeInteger(row[9])
            let weight = row[10].isEmpty ? nil : Double(row[10])
            guard row[10].isEmpty || (weight != nil && weight!.isFinite && weight! >= 0),
                  row[12] == "true" || row[12] == "false" else { throw InvalidFile(reason: "invalid weight or completion value.") }
            let reps = row[11].isEmpty ? nil : try nonnegativeInteger(row[11])
            guard !workouts[index].exercises[exerciseIndex].sets.contains(where: { $0.order == order }) else {
                throw InvalidFile(reason: "duplicate set number.")
            }
            workouts[index].exercises[exerciseIndex].sets.append(.init(order: order, weight: weight, reps: reps, completed: row[12] == "true"))
        }
        return workouts
    }

    private static func nonnegativeInteger(_ text: String) throws -> Int {
        guard let value = Int(text), value >= 0 else { throw InvalidFile(reason: "invalid set count or order.") }
        return value
    }

    private static func parseDate(_ text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: text)
    }

    // MARK: - CSV Records

    /// Handles quoted commas, escaped quotes, embedded newlines, CRLF, and an optional UTF-8 BOM.
    private static func parse(_ text: String) throws -> [[String]] {
        var text = text
        if text.first == "\u{FEFF}" { text.removeFirst() }
        let characters = Array(text.unicodeScalars)
        var records: [[String]] = [], record: [String] = []
        var field = "", quoted = false, closedQuote = false, index = 0
        while index < characters.count {
            let c = characters[index]
            if quoted {
                if c == "\"" {
                    if index + 1 < characters.count && characters[index + 1] == "\"" {
                        field.append("\""); index += 1
                    } else { quoted = false; closedQuote = true }
                } else { field.unicodeScalars.append(c) }
            } else if c == "," {
                record.append(field); field = ""; closedQuote = false
            } else if c == "\n" || c == "\r" {
                record.append(field)
                if record != [""] { records.append(record) }
                record = []; field = ""; closedQuote = false
                if c == "\r", index + 1 < characters.count, characters[index + 1] == "\n" { index += 1 }
            } else if c == "\"", field.isEmpty, !closedQuote {
                quoted = true
            } else {
                guard !closedQuote, c != "\"" else { throw InvalidFile(reason: "malformed CSV quoting.") }
                field.unicodeScalars.append(c)
            }
            index += 1
        }
        guard !quoted else { throw InvalidFile(reason: "an unfinished quoted field.") }
        if !record.isEmpty || !field.isEmpty || closedQuote { record.append(field); records.append(record) }
        return records
    }
}
