@testable import Card_Golf_Scoresheet
import SwiftData
import Testing

struct PlayerTests {
    @Test
    func `a player with no finished cards has no stats`() throws {
        let game = try TestGame(players: ["Ann"])
        let ann = game.players[0]
        game.score(ann, holes: [1: 4])

        #expect(ann.cardsPlayed == 0)
        #expect(ann.averageScore == nil)
        #expect(ann.bestScore == nil)
        #expect(ann.worstScore == nil)
        #expect(ann.wins == 0)
        #expect(ann.winRate == 0)
    }

    @Test
    func `stats count finished cards only`() throws {
        let game = try TestGame(players: ["Ann", "Ben"])
        let (ann, ben) = (game.players[0], game.players[1])
        game.score(ann, holes: [1: 10])
        game.score(ben, holes: [1: 12])
        game.card.markAsFinished()

        let second = game.addCard(players: [ann, ben])
        game.score(ann, holes: [1: 20], on: second)
        game.score(ben, holes: [1: 5], on: second)
        second.markAsFinished()

        let unfinished = game.addCard(players: [ann, ben])
        game.score(ann, holes: [1: 1], on: unfinished)

        #expect(ann.cardsPlayed == 2)
        #expect(ann.averageScore == 15)
        #expect(ann.bestScore == 10)
        #expect(ann.worstScore == 20)
        #expect(ann.wins == 1)
        #expect(ann.winRate == 0.5)
        #expect(ann.scoreHistory.map(\.score).sorted() == [10, 20])
    }

    @Test
    func `a tie gives the win to every tied player`() throws {
        let game = try TestGame(players: ["Ann", "Ben", "Cat"])
        game.score(game.players[0], holes: [1: 4])
        game.score(game.players[1], holes: [1: 4])
        game.score(game.players[2], holes: [1: 7])
        game.card.markAsFinished()

        #expect(game.players.map(\.wins) == [1, 1, 0])
    }

    @Test
    func `best hole is the lowest single hole on a finished card`() throws {
        let game = try TestGame(players: ["Ann"])
        let ann = game.players[0]
        game.score(ann, holes: [1: 5, 2: 2, 3: 9])
        game.card.markAsFinished()

        #expect(ann.bestHole == 2)
    }
}
