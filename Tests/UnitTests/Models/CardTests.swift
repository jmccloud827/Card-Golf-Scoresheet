@testable import Card_Golf_Scoresheet
import SwiftData
import Testing

struct CardTests {
    @Test
    func `a new card has 18 hands with a score for each player`() throws {
        let game = try TestGame(players: ["Ann", "Ben"])

        #expect(game.card.hands.map(\.number) == Array(1 ... 18))
        #expect(game.card.hands.allSatisfy { $0.scores.map(\.playerName) == ["Ann", "Ben"] })
        #expect(game.card.players.map(\.name) == ["Ann", "Ben"])
    }

    @Test
    func `totals add up every hole and count unplayed holes as zero`() throws {
        let game = try TestGame(players: ["Ann"])
        let ann = game.players[0]
        game.score(ann, holes: [1: 4, 2: 3, 18: 7])

        #expect(game.card.getTotal(for: ann) == 14)
    }

    @Test
    func `front and back nine split the card in half`() throws {
        let game = try TestGame(players: ["Ann"])
        let ann = game.players[0]
        game.score(ann, holes: Dictionary(uniqueKeysWithValues: (1 ... 18).map { ($0, $0) }))

        #expect(game.card.getFront9(for: ann) == 45) // 1 + … + 9
        #expect(game.card.getBack9(for: ann) == 126) // 10 + … + 18
        #expect(game.card.getFront9(for: ann) + game.card.getBack9(for: ann) == game.card.getTotal(for: ann))
    }

    @Test
    func `running total counts holes up to and including the given one`() throws {
        let game = try TestGame(players: ["Ann"])
        let ann = game.players[0]
        game.score(ann, holes: [1: 2, 2: 5, 3: 1])

        #expect(game.card.getTotal(through: 2, for: ann) == 7)
    }

    @Test
    func `the lowest total wins`() throws {
        let game = try TestGame(players: ["Ann", "Ben", "Cat"])
        game.score(game.players[0], holes: [1: 6])
        game.score(game.players[1], holes: [1: 2])
        game.score(game.players[2], holes: [1: 9])

        #expect(game.card.winners.map(\.name) == ["Ben"])
    }

    @Test
    func `every player tied for the lowest total wins`() throws {
        let game = try TestGame(players: ["Ann", "Ben", "Cat"])
        game.score(game.players[0], holes: [1: 3])
        game.score(game.players[1], holes: [1: 8])
        game.score(game.players[2], holes: [1: 3])

        #expect(game.card.winners.map(\.name) == ["Ann", "Cat"])
        #expect(game.card.isWinner(game.players[2]))
        #expect(!game.card.isWinner(game.players[1]))
    }

    @Test
    func `a card with no players has no winner`() throws {
        let game = try TestGame(players: [])

        #expect(game.card.winners.isEmpty)
    }
}
