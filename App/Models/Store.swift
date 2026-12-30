import Foundation
import Observation
import OSLog
import SwiftData

/// Opens the app's SwiftData store (DATA-004).
///
/// If the store can't be opened (a full disk, a damaged file, a model this version can't migrate),
/// `state` is `.failed` and the app shows `StoreError` instead of crashing. The data is left as it is.
@Observable
final class Store {
    enum State {
        case opened(ModelContainer)
        case failed(any Error)
    }

    /// Set by the UI tests: data lives in memory only and starts empty, so tests never touch real data (DATA-005).
    static let isUITesting = ProcessInfo.processInfo.arguments.contains("-UITesting")

    private(set) var state: State

    init() {
        state = Self.makeState()
    }

    /// Creates a container for the current schema, migrating older stores with `AppMigrationPlan`.
    static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        try makeContainer(configuration: ModelConfiguration(isStoredInMemoryOnly: inMemory))
    }

    /// Creates a container for a given configuration. The migration tests use it to open a copy of an old store.
    static func makeContainer(configuration: ModelConfiguration) throws -> ModelContainer {
        try ModelContainer(for: Schema(versionedSchema: SchemaV1.self),
                           migrationPlan: AppMigrationPlan.self,
                           configurations: configuration)
    }

    /// Tries again, for example after the user frees up storage.
    func open() {
        state = Self.makeState()
    }

    private static func makeState() -> State {
        do {
            let container = try makeContainer(inMemory: isUITesting)
            #if DEBUG
                if !isUITesting {
                    seedExamplesIfEmpty(container.mainContext)
                }
            #endif
            return .opened(container)
        } catch {
            Logger.store.error("Couldn't open the store: \(error.localizedDescription)")
            return .failed(error)
        }
    }

    #if DEBUG
        /// Debug builds start with the example players and cards when there are no cards.
        private static func seedExamplesIfEmpty(_ context: ModelContext) {
            do {
                guard try context.fetchCount(FetchDescriptor<Card>()) == 0 else {
                    return
                }
                Player.examples.forEach(context.insert)
                Card.examples.forEach(context.insert)
                try context.save()
            } catch {
                Logger.store.error("Couldn't add the example data: \(error.localizedDescription)")
            }
        }
    #endif
}

extension ModelContext {
    /// Saves newly inserted models now instead of at the next autosave.
    ///
    /// A model has a temporary `persistentModelID` until it's first saved. A `Route` made with that ID
    /// stops working at the save, so call this before the user can open the new model.
    func saveNewModels() {
        do {
            try save()
        } catch {
            Logger.store.error("Couldn't save new models: \(error.localizedDescription)")
        }
    }
}
