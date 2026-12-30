import SFSafeSymbols
import SwiftData
import SwiftUI

struct NewCardEditor: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Player.created, order: .reverse) private var players: [Player]
    @Query(sort: \Card.created, order: .reverse) private var cards: [Card]
    
    @State private var name = ""
    @State private var selectedPlayers: [Player] = []
    /// Players made with "Add New Player". They're saved only if the card is created with them.
    @State private var newPlayers: [Player] = []

    var body: some View {
        NavigationStack {
            List {
                TextField("Name", text: $name)
                
                Section {
                    Button {
                        let player = Player(name: "Player \(players.count + newPlayers.count + 1)")
                        newPlayers.append(player)
                        selectedPlayers.append(player)
                    } label: {
                        Label("Add New Player", systemSymbol: .plus)
                    }

                    ForEach(selectedPlayers, id: \.id) { player in
                        SelectablePlayerLabel(player: player, selectedPlayers: $selectedPlayers)
                            .id("selected-\(player.id)")
                    }
                    .onMove { source, destination in
                        selectedPlayers.move(fromOffsets: source, toOffset: destination)
                    }
                } header: {
                    Text("Players (\(selectedPlayers.count))")
                        .contentTransition(.numericText())
                }
                .alignmentGuide(.listRowSeparatorLeading) { _ in
                    0
                }

                Section("Recent Players") {
                    ForEach((newPlayers + players).filter { !selectedPlayers.contains($0) }, id: \.id) { player in
                        SelectablePlayerLabel(player: player, selectedPlayers: $selectedPlayers)
                            .id("recent-\(player.id)")
                    }
                }
                .alignmentGuide(.listRowSeparatorLeading) { _ in
                    0
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) {
                        dismiss()
                    }
                }

                ToolbarItem {
                    EditButton()
                        .disabled(selectedPlayers.count < 2)
                }

                ToolbarItem {
                    Button("Create", role: .confirm) {
                        for player in newPlayers where selectedPlayers.contains(player) {
                            modelContext.insert(player)
                        }
                        modelContext.insert(Card(name: name, players: selectedPlayers))
                        modelContext.saveNewModels()

                        dismiss()
                    }
                    .disabled(selectedPlayers.count < 2)
                }
            }
            .navigationTitle("New Card")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                name = "Card \(cards.count + 1)"
            }
        }
    }
}

struct SelectablePlayerLabel: View {
    let player: Player
    @Binding var selectedPlayers: [Player]
    
    var body: some View {
        HStack {
            PlayerLabelEditor(player: player)
            
            Button {
                withAnimation {
                    if selectedPlayers.contains(player) {
                        selectedPlayers.removeAll { $0.id == player.id }
                    } else {
                        selectedPlayers.append(player)
                    }
                }
            } label: {
                Image(systemSymbol: selectedPlayers.contains(player) ? .minusCircleFill : .plusCircleFill)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 25, height: 25)
                    .labelStyle(.iconOnly)
                    .foregroundStyle(selectedPlayers.contains(player) ? .red : .green)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(selectedPlayers.contains(player) ? "Remove \(player.name)" : "Add \(player.name)")
        }
    }
}

#Preview {
    NewCardEditor()
        .modelContainer(.previewContainer)
}
