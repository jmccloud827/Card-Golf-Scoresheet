/// The score field focused in the grid: a hole (an index into `Card.hands`) and a player (an index into `Card.players`).
///
/// Fields are ordered hole by hole, and player by player within a hole, the way the keyboard's
/// Previous and Next buttons move. Both stop at the ends of the card instead of leaving it.
nonisolated struct ScorePosition: Hashable {
    let hole: Int
    let player: Int

    /// The field after this one, or `nil` on the last field.
    func next(holes: Int, players: Int) -> Self? {
        position(offset: 1, holes: holes, players: players)
    }

    /// The field before this one, or `nil` on the first field.
    func previous(holes: Int, players: Int) -> Self? {
        position(offset: -1, holes: holes, players: players)
    }

    private func position(offset: Int, holes: Int, players: Int) -> Self? {
        guard players > 0 else {
            return nil
        }
        let index = hole * players + player + offset
        guard (0 ..< holes * players).contains(index) else {
            return nil
        }
        return Self(hole: index / players, player: index % players)
    }
}
