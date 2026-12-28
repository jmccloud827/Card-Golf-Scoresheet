import Foundation
import OSLog

extension Logger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "Card-Golf-Scoresheet"

    /// Opening, seeding and saving the SwiftData store.
    static let store = Logger(subsystem: subsystem, category: "Store")

    /// Picking and saving player photos.
    static let photos = Logger(subsystem: subsystem, category: "Photos")
}
