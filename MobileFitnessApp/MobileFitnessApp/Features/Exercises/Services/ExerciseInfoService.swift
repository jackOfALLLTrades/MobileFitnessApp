//
//  ExerciseInfoService.swift
//  MobileFitnessApp
//
//  Created by Zaynab Tabassi on 11/30/26.
//

import Foundation

struct ExerciseInfo: Codable {

    let name: String
    let description: String
    let primaryMuscles: [String]
    let secondaryMuscles: [String]
    let equipment: [String]
    let imageURL: URL?
}

enum ExerciseInfoError: Error {
    case notFound
}

struct ExerciseInfoService {

    private let baseURL = "https://wger.de/api/v2/exerciseinfo/"
    private let cacheKeyPrefix = "exerciseInfo.v2."
    private let englishLanguageID = 2

    func info(for exerciseName: String) async throws -> ExerciseInfo {

        if let cached = cachedInfo(for: exerciseName) {
            return cached
        }

        let info: ExerciseInfo

        if let id = WgerExerciseIDs.id(for: exerciseName) {
            info = try await fetchExercise(id: id)
        } else {
            info = try await searchExercise(named: exerciseName)
        }

        save(info, for: exerciseName)
        return info
    }

    // MARK: - Network

    private func fetchExercise(id: Int) async throws -> ExerciseInfo {

        let url = URL(string: "\(baseURL)\(id)/?format=json")!
        let (data, response) = try await URLSession.shared.data(from: url)

        try checkResponse(response)

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let exercise = try decoder.decode(WgerExercise.self, from: data)

        guard let translation = englishTranslation(of: exercise) else {
            throw ExerciseInfoError.notFound
        }

        return makeInfo(from: exercise, translation: translation)
    }

    private func searchExercise(named exerciseName: String) async throws -> ExerciseInfo {

        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "name__search", value: exerciseName),
            URLQueryItem(name: "language__code", value: "en"),
            URLQueryItem(name: "limit", value: "5"),
            URLQueryItem(name: "format", value: "json")
        ]

        let (data, response) = try await URLSession.shared.data(from: components.url!)

        try checkResponse(response)

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let page = try decoder.decode(WgerPage.self, from: data)

        let searchName = exerciseName.lowercased()

        for exercise in page.results {
            if let translation = englishTranslation(of: exercise),
               translation.name.lowercased() == searchName {
                return makeInfo(from: exercise, translation: translation)
            }
        }

        for exercise in page.results {
            if let translation = englishTranslation(of: exercise),
               translation.name.lowercased().contains(searchName) {
                return makeInfo(from: exercise, translation: translation)
            }
        }

        throw ExerciseInfoError.notFound
    }

    private func checkResponse(_ response: URLResponse) throws {

        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        if http.statusCode == 404 {
            throw ExerciseInfoError.notFound
        }

        if http.statusCode != 200 {
            throw URLError(.badServerResponse)
        }
    }

    // MARK: - Turning the api data into ExerciseInfo

    private func englishTranslation(of exercise: WgerExercise) -> WgerTranslation? {

        for translation in exercise.translations {
            if translation.language == englishLanguageID {
                return translation
            }
        }
        return nil
    }

    private func makeInfo(from exercise: WgerExercise, translation: WgerTranslation) -> ExerciseInfo {

        var primaryMuscles: [String] = []
        for muscle in exercise.muscles {
            primaryMuscles.append(muscle.displayName)
        }

        var secondaryMuscles: [String] = []
        for muscle in exercise.musclesSecondary {
            secondaryMuscles.append(muscle.displayName)
        }

        var equipment: [String] = []
        for item in exercise.equipment {
            equipment.append(item.name)
        }

        var imageURL: URL? = nil
        for image in exercise.images {
            if image.isMain {
                imageURL = URL(string: image.image)
                break
            }
        }
        if imageURL == nil, let firstImage = exercise.images.first {
            imageURL = URL(string: firstImage.image)
        }

        return ExerciseInfo(
            name: translation.name,
            description: removeHTML(from: translation.description),
            primaryMuscles: primaryMuscles,
            secondaryMuscles: secondaryMuscles,
            equipment: equipment,
            imageURL: imageURL
        )
    }

    private func removeHTML(from html: String) -> String {

        let spaced = html
            .replacingOccurrences(of: "</p>", with: "\n\n")
            .replacingOccurrences(of: "<li>", with: "• ")
            .replacingOccurrences(of: "</li>", with: "\n")

        var text = ""
        var insideTag = false

        for character in spaced {
            if character == "<" {
                insideTag = true
            } else if character == ">" {
                insideTag = false
            } else if !insideTag {
                text.append(character)
            }
        }

        text = text
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")

        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Saving

    private func cachedInfo(for exerciseName: String) -> ExerciseInfo? {

        let key = cacheKeyPrefix + exerciseName.lowercased()

        guard let data = UserDefaults.standard.data(forKey: key) else {
            return nil
        }
        return try? JSONDecoder().decode(ExerciseInfo.self, from: data)
    }

    private func save(_ info: ExerciseInfo, for exerciseName: String) {

        let key = cacheKeyPrefix + exerciseName.lowercased()

        if let data = try? JSONEncoder().encode(info) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

// MARK: - What the wger json looks like (only the parts we use)

struct WgerPage: Decodable {
    let results: [WgerExercise]
}

struct WgerExercise: Decodable {
    let muscles: [WgerMuscle]
    let musclesSecondary: [WgerMuscle]
    let equipment: [WgerEquipment]
    let images: [WgerImage]
    let translations: [WgerTranslation]
}

struct WgerTranslation: Decodable {
    let name: String
    let description: String
    let language: Int
}

struct WgerMuscle: Decodable {
    let name: String
    let nameEn: String?

    var displayName: String {
        if let nameEn = nameEn, !nameEn.isEmpty {
            return nameEn
        }
        return name
    }
}

struct WgerEquipment: Decodable {
    let name: String
}

struct WgerImage: Decodable {
    let image: String
    let isMain: Bool
}
