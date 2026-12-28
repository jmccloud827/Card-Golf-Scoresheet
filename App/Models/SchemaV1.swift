import Foundation
import SwiftData

/// The first shipped version of the data model (DATA-001).
///
/// The stored properties match the models the app shipped before it had a versioned schema,
/// so stores already on people's devices open without a migration. Never edit a schema
/// version after it ships: copy the models into `SchemaV2`, change them there, and add a
/// migration stage to `AppMigrationPlan` (DATA-003). Computed properties and logic live in
/// extensions, in `Card.swift` and `Player.swift`.
enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Card.self, Card.Hand.self, Card.Hand.Score.self, Card.PlayerOrder.self, Player.self]
    }

    @Model
    final class Card {
        var name: String
        /// Players outlive their cards (DATA-010).
        @Relationship(deleteRule: .nullify) var persistedPlayers: [Player]
        @Relationship(deleteRule: .cascade) var playerOrder: [PlayerOrder]
        @Relationship(deleteRule: .cascade) var persistedHands: [Hand]
        var created = Date.now
        var finished: Date?

        init(name: String, players: [Player]) {
            self.name = name
            self.persistedPlayers = players
            self.playerOrder = players.enumerated().map { .init(order: $0, playerID: $1.id) }
            self.persistedHands = []
            for index in 1 ... 18 {
                let hand = Hand(number: index, players: self.players, belongsTo: self)
                self.persistedHands.append(hand)
            }

            for player in players {
                player.cards.append(self)
            }
        }

        @Model
        final class Hand {
            var number: Int
            @Relationship(deleteRule: .cascade) var persistedScores: [Score]

            /// The card this hand is on. Deleting the card deletes its hands.
            var belongsTo: Card

            init(number: Int, players: [Player], belongsTo: Card) {
                self.number = number
                self.persistedScores = players.map { .init(player: $0) }
                self.belongsTo = belongsTo
            }

            @Model
            final class Score {
                var playerID: UUID
                var playerName: String
                var value: Int?

                init(player: Player) {
                    self.playerID = player.id
                    self.playerName = player.name
                }
            }
        }

        @Model
        final class PlayerOrder {
            var order: Int
            var playerID: UUID

            init(order: Int, playerID: UUID) {
                self.order = order
                self.playerID = playerID
            }
        }
    }

    @Model
    final class Player {
        var id = UUID()
        var name: String
        /// A small JPEG (see `UIImage.avatarData()`), kept in a file beside the store rather than inside it (DATA-011).
        @Attribute(.externalStorage) var picture: Data?
        var created = Date.now
        var avatarColorIndex = 0
        var avatarEmoji = "🙂"
        /// Deleting a player leaves their cards (DATA-010).
        @Relationship(deleteRule: .nullify, inverse: \Card.persistedPlayers) var cards: [Card] = []

        init(name: String) {
            self.name = name
            self.avatarColorIndex = AvatarColor.allCases.randomElement()?.rawValue ?? 0
            self.avatarEmoji = Self.emojiOptions.randomElement() ?? "🙂"
        }
    }
}

/// The current version of each model. Point these at the newest schema when you add one.
typealias Card = SchemaV1.Card
typealias Player = SchemaV1.Player
