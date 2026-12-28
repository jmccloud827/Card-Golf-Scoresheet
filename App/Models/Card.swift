import Foundation

extension Card {
    /// The card's players, in the order they were added.
    var players: [Player] {
        get {
            playerOrder
                .sorted { $0.order < $1.order }
                .compactMap { order in
                    persistedPlayers.first { $0.id == order.playerID }
                }
        }

        set {
            persistedPlayers = newValue
        }
    }

    var hands: [Hand] {
        get {
            persistedHands.sorted { $0.number < $1.number }
        }

        set {
            persistedHands = newValue
        }
    }

    /// Every player tied for the lowest total. Each of them gets the win. Empty if the card has no players.
    var winners: [Player] {
        let totals = players.map { (player: $0, total: getTotal(for: $0)) }
        guard let lowest = totals.map(\.total).min() else {
            return []
        }
        return totals.filter { $0.total == lowest }.map(\.player)
    }

    func isWinner(_ player: Player) -> Bool {
        winners.contains { $0.id == player.id }
    }

    func getHands(for player: Player) -> [Hand.Score] {
        hands.compactMap { $0.score(for: player) }
    }

    func getTotal(for player: Player) -> Int {
        getHands(for: player).reduce(0) { $0 + ($1.value ?? 0) }
    }

    func getFront9(for player: Player) -> Int {
        getHands(for: player).prefix(9).reduce(0) { $0 + ($1.value ?? 0) }
    }

    func getBack9(for player: Player) -> Int {
        getHands(for: player).suffix(9).reduce(0) { $0 + ($1.value ?? 0) }
    }

    func getTotal(through holeNumber: Int, for player: Player) -> Int {
        getHands(for: player).prefix(holeNumber).reduce(0) { $0 + ($1.value ?? 0) }
    }

    func markAsFinished() {
        finished = .now
    }
}

extension Card.Hand {
    /// The hand's scores, in the card's player order.
    var scores: [Score] {
        get {
            belongsTo.playerOrder
                .sorted { $0.order < $1.order }
                .compactMap { order in
                    persistedScores.first { $0.playerID == order.playerID }
                }
        }

        set {
            persistedScores = newValue
        }
    }

    func score(for player: Player) -> Score? {
        persistedScores.first { $0.playerID == player.id }
    }
}

extension Card {
    static let example1 = Card(name: "Card 1", players: Player.examples).randomResult(daysAgo: 8)
    static let example2 = Card(name: "Card 2", players: Player.examples).randomResult(daysAgo: 7)
    static let example3 = Card(name: "Card 3", players: Player.examples).randomResult(daysAgo: 6)
    static let example4 = Card(name: "Card 4", players: Player.examples).randomResult(daysAgo: 5)
    static let example5 = Card(name: "Card 5", players: Player.examples).randomResult(daysAgo: 4)
    static let example6 = Card(name: "Card 6", players: Player.examples).randomResult(daysAgo: 3)
    static let example7 = Card(name: "Card 7", players: Player.examples).randomResult(daysAgo: 2)
    static let example8 = Card(name: "Card 8", players: Player.examples).randomResult(daysAgo: 1)
    static let example9 = Card(name: "Card 9", players: Player.examples).randomResult(daysAgo: 0)

    static let examples: [Card] = [.example1, .example2, .example3, .example4, .example5, .example6, .example7, .example8, .example9]

    private func randomResult(daysAgo: Int) -> Card {
        for hand in self.hands {
            for score in hand.scores {
                score.value = Int.random(in: 0 ... 20)
            }
        }

        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        created = date
        finished = date.addingTimeInterval(90 * 60)

        return self
    }
}
