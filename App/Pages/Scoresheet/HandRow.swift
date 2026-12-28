import SwiftUI

struct HandRow: View {
    @Environment(Card.self) private var card
    
    @Binding var hand: Card.Hand
    var scorePosition: FocusState<Int?>.Binding
    
    private var isAlternateRow: Bool {
        !hand.number.isMultiple(of: 2)
    }

    var body: some View {
        GridRow {
            HStack(spacing: 0) {
                GridColumnRule()

                Text("\(hand.number)")
                    .padding(.horizontal, 5)
                    .padding(.vertical, 5)

                Spacer(minLength: 0)

                GridColumnRule()
            }
            .background {
                if isAlternateRow {
                    Color.secondary.opacity(0.035)
                }

                if let scorePosition = scorePosition.wrappedValue {
                    let mod = scorePosition % card.players.count
                    if scorePosition - mod == hand.number * card.players.count {
                        Color.secondary.opacity(0.25)
                    }
                }
            }

            ForEach($hand.scores.enumerated(), id: \.element.id) { index, $score in
                HStack(spacing: 0) {
                    Spacer(minLength: 0)

                    TextField("0", value: $score.value, format: .number)
                        .focused(scorePosition, equals: $hand.wrappedValue.number * card.players.count + index)
                        .multilineTextAlignment(.trailing)
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 5)

                    GridColumnRule()
                }
                .background {
                    if isAlternateRow {
                        Color.secondary.opacity(0.035)
                    }

                    if let scorePosition = scorePosition.wrappedValue {
                        let mod = scorePosition % card.players.count
                        if mod == index || scorePosition - mod == hand.number * card.players.count {
                            Color.secondary.opacity(0.25)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var hand = Card.example.hands[0]
    @Previewable @FocusState var scorePosition: Int?
    HandRow(hand: $hand, scorePosition: $scorePosition)
        .environment(Card.example)
}
