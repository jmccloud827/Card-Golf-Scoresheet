import SFSafeSymbols
import SwiftUI

struct RoundByRoundView: View {
    let card: Card
    @Binding var holeIndex: Int
    var topInset: CGFloat = 0

    /// Includes the hole, because neighbouring holes are loaded off screen and each has a field for every player.
    @FocusState private var scorePosition: ScorePosition?

    /// The player before the focused one on the same hole, or `nil` on the first.
    private var previousPosition: ScorePosition? {
        let position = scorePosition?.previous(holes: card.hands.count, players: card.players.count)
        return position?.hole == scorePosition?.hole ? position : nil
    }

    /// The player after the focused one on the same hole, or `nil` on the last.
    private var nextPosition: ScorePosition? {
        let position = scorePosition?.next(holes: card.hands.count, players: card.players.count)
        return position?.hole == scorePosition?.hole ? position : nil
    }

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
                    scorePosition = previousPosition
                } label: {
                    Label("Previous", systemSymbol: .chevronLeft)
                }
                .disabled(previousPosition == nil)

                Button {
                    scorePosition = nextPosition
                } label: {
                    Label("Next", systemSymbol: .chevronRight)
                }
                .disabled(nextPosition == nil)

                Spacer()

                Button {
                    scorePosition = nil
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
                                    .focused($scorePosition, equals: ScorePosition(hole: hand.number - 1, player: index))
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
