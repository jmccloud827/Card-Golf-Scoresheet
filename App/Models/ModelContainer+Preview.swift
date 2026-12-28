import SwiftData

extension ModelContainer {
    /// An in-memory container with the example players and cards, for previews (DATA-005, UI-002).
    ///
    /// Not limited to Debug builds: `#Preview` blocks are compiled in Release too.
    static var previewContainer: ModelContainer {
        do {
            let container = try Store.makeContainer(inMemory: true)
            Player.examples.forEach(container.mainContext.insert)
            Card.examples.forEach(container.mainContext.insert)
            return container
        } catch {
            fatalError("Couldn't create the preview container: \(error)")
        }
    }

    /// An empty in-memory container, for previews of empty states (UI-003).
    static var emptyPreviewContainer: ModelContainer {
        do {
            return try Store.makeContainer(inMemory: true)
        } catch {
            fatalError("Couldn't create the preview container: \(error)")
        }
    }
}
