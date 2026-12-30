import SFSafeSymbols
import SwiftData
import SwiftUI

struct CardsList: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Card.created, order: .reverse) private var cards: [Card]
    @Query(sort: \Player.created) private var players: [Player]
    
    @State private var isShowingNewCardSheet = false
    @State private var cardToDelete: Card?
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationSplitView {
            List {
                Section {} header: {
                    Text("Players")
                } footer: {}
                    .listSectionMargins(.vertical, 0)
                
                Section {} header: {} footer: {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(players) { player in
                                NavigationLink(value: Route.player(player.persistentModelID)) {
                                    PlayerLabel(player: player)
                                        .vertical()
                                }
                                .foregroundStyle(.foreground)
                            }

                            addPlayerButton
                        }
                        .padding(.vertical, 4)
                    }
                    .safeAreaPadding(.horizontal, 10)
                    .listRowInsets(.init())
                }
                .listSectionMargins(.all, 0)
                
                Section {
                    if cards.isEmpty {
                        ContentUnavailableView("No Cards",
                                               systemSymbol: .suitSpade,
                                               description: Text("New cards will appear here once added."))
                    } else {
                        ForEach(cards) { card in
                            NavigationLink(value: Route.card(card.persistentModelID)) {
                                CardLabel(card: card)
                            }
                            .swipeActions(allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    cardToDelete = card
                                    showDeleteConfirmation = true
                                } label: {
                                    Label("Delete", systemSymbol: .trash)
                                }

                                if card.finished == nil {
                                    Button {
                                        card.markAsFinished()
                                    } label: {
                                        Label("Mark as finished", systemSymbol: .checkmark)
                                    }
                                    .tint(.green)
                                }
                            }
                            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
                        }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    addCardButton
                }
            }
            // swiftlint:disable:next sheet_is_presented - a new card starts empty
            .fullScreenCover(isPresented: $isShowingNewCardSheet) {
                NewCardEditor()
            }
            .confirmationDialog("Delete “\(cardToDelete?.name ?? "")”?",
                                isPresented: $showDeleteConfirmation,
                                titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    if let cardToDelete {
                        modelContext.delete(cardToDelete)
                    }
                    cardToDelete = nil
                }

                Button("Cancel", role: .cancel) {
                    cardToDelete = nil
                }
            } message: {
                Text("This will permanently delete this card and its scores.")
            }
            .navigationTitle("Card Golf")
            .navigationDestination(for: Route.self) { route in
                destination(for: route)
            }
        } detail: {
            NoCardSelected()
        }
    }

    /// The one place each `Route` becomes a view (NAV-004).
    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case let .card(id):
            OpenCard(id: id)

        case let .player(id):
            if let player = modelContext.model(for: id) as? Player {
                PlayerDetails(player: player)
            } else {
                ContentUnavailableView("Player Not Found", systemSymbol: .personCropCircleBadgeQuestionmark)
            }
        }
    }

    private var addCardButton: some View {
        Button {
            isShowingNewCardSheet = true
        } label: {
            Label("Add Card", systemSymbol: .plus)
        }
    }

    private var addPlayerButton: some View {
        Button {
            let player = Player(name: "Player \(players.count + 1)")
            modelContext.insert(player)
            modelContext.saveNewModels()
        } label: {
            VStack(spacing: 6) {
                Circle()
                    .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [6]))
                    .foregroundStyle(.secondary)
                    .frame(width: 100, height: 100)
                    .overlay {
                        Image(systemSymbol: .plus)
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }

                Text("Add Player")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

/// The scoresheet of the card with this ID, for as long as the card exists.
///
/// On iPad the list stays beside the scoresheet, so the open card can be deleted. The query
/// notices, where a `Card` handed to `Scoresheet` would crash once its data is gone.
private struct OpenCard: View {
    @Query private var cards: [Card]

    init(id: PersistentIdentifier) {
        _cards = Query(filter: #Predicate<Card> { $0.persistentModelID == id }, sort: \.created)
    }

    var body: some View {
        if let card = cards.first {
            Scoresheet(card: card)
        } else {
            NoCardSelected()
        }
    }
}

private struct NoCardSelected: View {
    var body: some View {
        ContentUnavailableView("No Card Selected",
                               systemSymbol: .suitSpade,
                               description: Text("Choose a card from the list to view its scoresheet."))
    }
}

#Preview {
    CardsList()
        .modelContainer(.previewContainer)
}

#Preview("No Cards") {
    CardsList()
        .modelContainer(.emptyPreviewContainer)
}
