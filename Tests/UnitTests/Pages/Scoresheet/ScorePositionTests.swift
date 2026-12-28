@testable import Card_Golf_Scoresheet
import Testing

struct ScorePositionTests {
    @Test
    func `next moves to the next player, then to the first player of the next hole`() {
        #expect(ScorePosition(hole: 0, player: 0).next(holes: 18, players: 3) == ScorePosition(hole: 0, player: 1))
        #expect(ScorePosition(hole: 0, player: 2).next(holes: 18, players: 3) == ScorePosition(hole: 1, player: 0))
    }

    @Test
    func `previous moves back across a hole boundary`() {
        #expect(ScorePosition(hole: 1, player: 0).previous(holes: 18, players: 3) == ScorePosition(hole: 0, player: 2))
    }

    @Test
    func `there is nothing before the first field or after the last`() {
        #expect(ScorePosition(hole: 0, player: 0).previous(holes: 18, players: 3) == nil)
        #expect(ScorePosition(hole: 17, player: 2).next(holes: 18, players: 3) == nil)
    }

    @Test
    func `a card with no players has no fields to move to`() {
        #expect(ScorePosition(hole: 0, player: 0).next(holes: 18, players: 0) == nil)
    }
}
