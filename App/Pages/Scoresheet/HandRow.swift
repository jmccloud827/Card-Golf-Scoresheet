import SwiftUI

struct HandRow: View {
    @Binding var hand: Card.Hand
    var scorePosition: FocusState<ScorePosition?>.Binding
    
    private var isAlternateRow: Bool {
        !hand.number.isMultiple(of: 2)
    }

    private var isFocusedRow: Bool {
        scorePosition.wrappedValue?.hole == hand.number - 1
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

                if isFocusedRow {
                    Color.secondary.opacity(0.25)
                }
            }

            ForEach($hand.scores.enumerated(), id: \.element.id) { index, $score in
                HStack(spacing: 0) {
                    Spacer(minLength: 0)

                    TextField("0", value: $score.value, format: .number)
                        .focused(scorePosition, equals: ScorePosition(hole: hand.number - 1, player: index))
                        .accessibilityLabel("Hole \(hand.number), \(score.playerName)")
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

                    if isFocusedRow || scorePosition.wrappedValue?.player == index {
                        Color.secondary.opacity(0.25)
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var hand = Card.example.hands[0]
    @Previewable @FocusState var scorePosition: ScorePosition?
    HandRow(hand: $hand, scorePosition: $scorePosition)
}
