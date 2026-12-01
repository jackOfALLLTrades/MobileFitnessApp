//
//  ExerciseInfoViewModel.swift
//  Bodies
//
//  Created by Brooks Coleman on 12/1/26.
//

import Observation

@MainActor
@Observable
final class ExerciseInfoViewModel {
    enum State {
        case loading
        case loaded(ExerciseInfo)
        case failed(String)
    }

    private(set) var state: State = .loading
    private let service = ExerciseInfoService()

    func load(for exerciseName: String) async {
        state = .loading

        do {
            state = .loaded(try await service.info(for: exerciseName))
        } catch ExerciseInfoError.notFound {
            state = .failed("There's no info for this exercise yet. Custom exercises may not be in the exercise database.")
        } catch {
            state = .failed("Couldn't load info. Check your internet connection and try again.")
        }
    }
}
