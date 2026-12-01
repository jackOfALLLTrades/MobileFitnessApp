//
//  ExerciseProgressView.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/8/26.
//

import SwiftUI
import SwiftData
import Charts

struct ExerciseProgressView: View {
    @Query(
        filter: #Predicate<WorkoutSession> { $0.isCompleted == true },
        sort: \WorkoutSession.startDate
    )
    private var sessions: [WorkoutSession]
    
    @Query private var exercises: [Exercise]
    
    @AppStorage(AppPreferences.weightUnitKey)
    private var weightUnit: WorkoutWeightUnit = .pounds
    @AppStorage(AppPreferences.themeKey)
    private var theme: BodiesTheme = .light
    
    @State private var selectedExercise = ""
    
    private let calculator = ExerciseProgressCalculator()
    
    private var exerciseNames: [String] {
        calculator.loggedExerciseNames(in: sessions)
    }
    
    private var metric: ProgressMetric {
        calculator.metric(for: selectedExercise, in: sessions)
    }
    
    private var points: [ExerciseProgressPoint] {
        calculator.points(for: selectedExercise, in: sessions)
    }
    
    private var personalRecord: ExerciseProgressPoint? {
        points.max { $0.value < $1.value }
    }
    
    private var unitLabel: String {
        metric.unitLabel(weightUnit: weightUnit)
    }
    
    private var pickerSections: [ProgressPickerSection] {
        var groups: [String: [String]] = [:]
        
        for name in exerciseNames {
            let group = muscleGroup(for: name)
            groups[group, default: []].append(name)
        }
        
        var sections: [ProgressPickerSection] = []
        
        for group in ExerciseBrowser.muscleGroupOrder {
            if let names = groups[group] {
                sections.append(ProgressPickerSection(muscleGroup: group, names: names))
            }
        }
        
        for group in groups.keys.sorted()
                where !ExerciseBrowser.muscleGroupOrder.contains(group) {
            sections.append(
                ProgressPickerSection(muscleGroup: group, names: groups[group] ?? [])
            )
        }
        return sections
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if exerciseNames.isEmpty {
                Text("Finish a workout to see your progress.")
                    .foregroundStyle(.secondary)
            } else {
                Picker("Exercise", selection: $selectedExercise) {
                    ForEach(pickerSections) { section in
                        Section(section.muscleGroup) {
                            ForEach(section.names, id: \.self) { name in
                                Text(name).tag(name)
                            }
                        }
                    }
                }
                .pickerStyle(.menu)
                
                if let personalRecord {
                    Text(
                        "PR: \(formatted(personalRecord.value)) \(unitLabel) "
                        + "on \(personalRecord.date.formatted(.dateTime.month(.abbreviated).day()))"
                    )
                    .font(.headline)
                }
                
                Chart(points) { point in
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value(unitLabel, displayed(point.value))
                    )
                    .foregroundStyle(theme.accent)
                    PointMark(
                        x: .value("Date", point.date),
                        y: .value(unitLabel, displayed(point.value))
                    )
                    .foregroundStyle(theme.accent)
                }
                .chartYAxisLabel(unitLabel)
                .chartPlotStyle { plotArea in
                    plotArea.background(theme.surface)
                }
                .frame(height: 220)
                .padding(8)
                .background(theme.surface, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.vertical, 8)
        .onAppear(perform: selectFirstExerciseIfNeeded)
        .onChange(of: exerciseNames) { _, _ in
            selectFirstExerciseIfNeeded()
        }
    }
    
    private func displayed(_ value: Double) -> Double {
        metric == .weight ? weightUnit.displayedWeight(fromPounds: value) : value
    }
    
    private func formatted(_ value: Double) -> String {
        metric == .weight
        ? WorkoutWeightFormatter.string(from: value, unit: weightUnit)
        : Int(value).formatted()
    }
    
    private func selectFirstExerciseIfNeeded() {
        if !exerciseNames.contains(selectedExercise) {
            selectedExercise = exerciseNames.first ?? ""
        }
    }
    
    private func muscleGroup(for exerciseName: String) -> String {
        var group: String? = nil
        
        for exercise in exercises where exercise.name == exerciseName {
            if let savedGroup = exercise.muscleGroup, !savedGroup.isEmpty {
                group = savedGroup
            }
        }
        
        if group == nil {
            for definition in ExerciseCatalog.builtInExercises where definition.name == exerciseName {
                group = definition.muscleGroup
            }
        }
        
        guard let group else {
            return "Other"
        }
        
        for knownGroup in ExerciseBrowser.muscleGroupOrder {
            if knownGroup.caseInsensitiveCompare(group) == .orderedSame {
                return knownGroup
            }
        }
        return group
    }
}

struct ProgressPickerSection: Identifiable {
    let muscleGroup: String
    let names: [String]

    var id: String { muscleGroup }
}

