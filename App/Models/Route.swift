import SwiftData

/// A screen the card list can push (NAV-002). Routes carry IDs rather than model objects (NAV-007).
enum Route: Hashable {
    case card(PersistentIdentifier)
    case player(PersistentIdentifier)
    case about
}
