@testable import Card_Golf_Scoresheet
import Foundation
import SwiftData
import Testing

struct StoreTests {
    @Test
    func `deleting a card deletes its hands, scores and player order but keeps the players`() throws {
        let game = try TestGame(players: ["Ann", "Ben"])
        let other = game.addCard(players: game.players)
        try game.context.save()

        game.context.delete(game.card)
        try game.context.save()

        let context = game.context
        #expect(try context.fetchCount(FetchDescriptor<Card>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<Card.Hand>()) == 18)
        #expect(try context.fetchCount(FetchDescriptor<Card.Hand.Score>()) == 36)
        #expect(try context.fetchCount(FetchDescriptor<Card.PlayerOrder>()) == 2)
        #expect(try context.fetchCount(FetchDescriptor<Player>()) == 2)
        #expect(game.players.allSatisfy { $0.cards.map(\.id) == [other.id] })
    }

    /// `PreVersioning.store` was saved by the app before it had a versioned schema (DATA-003, TEST-005).
    /// Every schema version must still open it without losing data.
    @Test
    func `a store saved before the versioned schema opens with its data`() throws {
        let bundle = Bundle(for: BundleToken.self)
        let fixture = try #require(bundle.url(forResource: "PreVersioning", withExtension: "store"))
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let copy = folder.appending(path: "default.store")
        try FileManager.default.copyItem(at: fixture, to: copy)

        let container = try Store.makeContainer(configuration: ModelConfiguration(url: copy))
        let context = container.mainContext

        let cards = try context.fetch(FetchDescriptor<Card>(sortBy: [SortDescriptor(\.name)]))
        #expect(cards.map(\.name) == ["Old card", "Second"])
        #expect(try context.fetchCount(FetchDescriptor<Card.Hand>()) == 36)
        #expect(try context.fetchCount(FetchDescriptor<Card.Hand.Score>()) == 54)

        let card = try #require(cards.first)
        #expect(card.players.map(\.name) == ["Alice", "Bob"])
        #expect(card.hands[0].scores.map(\.value) == [3, 5])
        #expect(card.finished != nil)
        #expect(card.winners.map(\.name) == ["Alice"])

        // Photos were stored inside the database before `.externalStorage`; they must still load.
        let alice = try #require(card.players.first)
        #expect(alice.picture == Data((0 ..< 200_000).map { UInt8($0 % 251) }))
    }
}

private final class BundleToken {}
