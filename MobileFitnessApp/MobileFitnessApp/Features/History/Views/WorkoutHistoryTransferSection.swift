//
//  WorkoutHistoryTransferSection.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import Foundation
import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct WorkoutHistoryTransferSection: View {
    @Environment(\.modelContext) private var modelContext
    @State private var showingExporter = false
    @State private var showingImporter = false
    @State private var document = WorkoutHistoryCSVDocument()
    @State private var message: String?

    var body: some View {
        Section {
            Button {
                do {
                    document = WorkoutHistoryCSVDocument(text: try transfer.exportCSV())
                    showingExporter = true
                } catch { message = error.localizedDescription }
            } label: {
                Label("Export Workout History", systemImage: "square.and.arrow.up")
            }
            Button {
                showingImporter = true
            } label: {
                Label("Import Workout History", systemImage: "square.and.arrow.down")
            }
        } header: {
            Text("Workout Backup")
        } footer: {
            Text("Export finished workouts to Files before reinstalling or resetting the app. Import a Bodies CSV to restore them. Exact matches are skipped. Includes sets and notes; routines and active workouts are not included. Weights in the CSV are pounds regardless of your display units.")
        }
        .themeListRow()
        .fileExporter(
            isPresented: $showingExporter,
            document: document,
            contentType: .commaSeparatedText,
            defaultFilename: "Bodies-Workouts-\(Date.now.formatted(.iso8601.year().month().day().dateSeparator(.dash)))"
        ) { result in
            switch result {
            case .success: message = "Workout history exported. Keep the CSV in Files so it remains available if you reinstall Bodies."
            case .failure(let error):
                if (error as NSError).code != NSUserCancelledError { message = error.localizedDescription }
            }
        }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.commaSeparatedText, .plainText]) { result in
            switch result {
            case .success(let url): importFile(url)
            case .failure(let error):
                if (error as NSError).code != NSUserCancelledError { message = error.localizedDescription }
            }
        }
        .alert("Workout Backup", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(message ?? "")
        }
    }

    private var transfer: WorkoutHistoryTransferService {
        WorkoutHistoryTransferService(container: modelContext.container)
    }

    private func importFile(_ url: URL) {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            guard size <= 20_000_000 else {
                throw WorkoutHistoryCSV.InvalidFile(reason: "the file exceeds 20 MB.")
            }
            let csv = try String(contentsOf: url, encoding: .utf8)
            let result = try transfer.importCSV(csv)
            message = "Imported \(result.imported) workouts. Skipped \(result.skipped) exact matches. Your existing history and routines were kept."
        } catch { message = error.localizedDescription }
    }
}

private struct WorkoutHistoryCSVDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.commaSeparatedText] }
    var text = ""

    init(text: String = "") { self.text = text }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let text = String(data: data, encoding: .utf8) else { throw CocoaError(.fileReadCorruptFile) }
        self.text = text
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}
