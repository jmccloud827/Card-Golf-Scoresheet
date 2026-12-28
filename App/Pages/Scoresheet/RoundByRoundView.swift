import SFSafeSymbols
import SwiftUI

struct RoundByRoundView: View {
    let card: Card
    @Binding var holeIndex: Int
    var topInset: CGFloat = 0

    @FocusState private var focusedPlayerIndex: Int?

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(card.hands.indices, id: \.self) { index in
                    playerList(for: card.hands[index])
                        .containerRelativeFrame(.horizontal)
                        .id(index)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: Binding(get: { Optional(holeIndex) }, set: { holeIndex = $0 ?? holeIndex }))
        .scrollIndicators(.hidden)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Button {
                    focusedPlayerIndex = focusedPlayerIndex.map { max(0, $0 - 1) }
                } label: {
                    Label("Previous", systemSymbol: .chevronLeft)
                }

                Button {
                    focusedPlayerIndex = focusedPlayerIndex.map { min(card.players.count - 1, $0 + 1) }
                } label: {
                    Label("Next", systemSymbol: .chevronRight)
                }

                Spacer()

                Button {
                    focusedPlayerIndex = nil
                } label: {
                    Label("Dismiss Keyboard", systemSymbol: .keyboardChevronCompactDown)
                }
            }
        }
    }

    private func playerList(for hand: Card.Hand) -> some View {
        GeometryReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(card.players.enumerated(), id: \.element.id) { index, player in
                        HStack(spacing: 12) {
                            PlayerImage(player: player)
                                .frame(width: 36, height: 36)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(player.name)
                                    .fontWeight(.medium)

                                Text("Total: \(card.getTotal(through: hand.number, for: player))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            HStack(spacing: 12) {
                                StepperButton(label: "Lower \(player.name)’s Score", symbol: .minusCircleFill, tint: .secondary) {
                                    let score = hand.scores[index]
                                    score.value = (score.value ?? 0) - 1
                                }

                                TextField("0", value: scoreBinding(hand: hand, index: index), format: .number)
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.center)
                                    .font(.title3.bold())
                                    .monospacedDigit()
                                    .frame(width: 44)
                                    .focused($focusedPlayerIndex, equals: index)
                                    .accessibilityLabel("\(player.name)’s Score")

                                StepperButton(label: "Raise \(player.name)’s Score", symbol: .plusCircleFill, tint: .accentColor) {
                                    let score = hand.scores[index]
                                    score.value = (score.value ?? 0) + 1
                                }
                            }
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal)

                        if player.id != card.players.last?.id {
                            Divider()
                                .padding(.leading, 60)
                        }
                    }
                }
                .scoreCardStyle(borderOpacity: 0.15, shadowOpacity: 0.06, shadowRadius: 8, shadowY: 3)
                .padding(.horizontal)
                .padding(.vertical, 12)
                .frame(minHeight: max(proxy.size.height - topInset, 0), alignment: .center)
            }
            .safeAreaPadding(.top, topInset)
        }
    }

    private func scoreBinding(hand: Card.Hand, index: Int) -> Binding<Int?> {
        Binding(get: { hand.scores[index].value },
                set: { hand.scores[index].value = $0 })
    }
}

#Preview {
    @Previewable @State var holeIndex = 0
    RoundByRoundView(card: .example, holeIndex: $holeIndex)
}
