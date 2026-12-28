@testable import Card_Golf_Scoresheet
import SwiftData

/// One card in a fresh in-memory store, with helpers for entering scores.
struct TestGame {
    let container: ModelContainer
    let players: [Player]
    let card: Card

    var context: ModelContext {
        container.mainContext
    }

    init(players names: [String]) throws {
        container = try Store.makeContainer(inMemory: true)
        players = names.map(Player.init(name:))
        players.forEach(container.mainContext.insert)
        card = Card(name: "Test card", players: players)
        container.mainContext.insert(card)
    }

    @discardableResult
    func addCard(players: [Player]) -> Card {
        let card = Card(name: "Another card", players: players)
        context.insert(card)
        return card
    }

    /// Sets the player's score on each hole number given, on `card` (the game's own card by default).
    func score(_ player: Player, holes: [Int: Int], on card: Card? = nil) {
        let card = card ?? self.card
        for (number, value) in holes {
            card.hands[number - 1].score(for: player)?.value = value
        }
    }
}
