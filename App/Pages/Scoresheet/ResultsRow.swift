import SwiftUI

struct ResultsRow: View {
    let label: String
    let scores: [Int]
    let tint: Color
    var emphasized: Bool = false
    let scorePosition: ScorePosition?

    var body: some View {
        GridRow {
            HStack(spacing: 0) {
                GridColumnRule()

                Text(label)
                    .font(emphasized ? .subheadline.bold() : .subheadline)
                    .foregroundStyle(emphasized ? .primary : .secondary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 5)

                Spacer(minLength: 0)

                GridColumnRule()
            }

            ForEach(scores.enumerated(), id: \.offset) { index, score in
                HStack(spacing: 0) {
                    Spacer(minLength: 0)

                    Text("\(score)")
                        .font(emphasized ? .body.bold() : .body)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 5)

                    GridColumnRule()
                }
                .background {
                    if scorePosition?.player == index {
                        Color.secondary.opacity(0.2)
                    }

                    tint.opacity(emphasized ? 0.18 : 0.12)
                }
            }
        }
    }
}

#Preview {
    ResultsRow(label: "Total", scores: [36, 40, 42], tint: .accentColor, emphasized: true, scorePosition: nil)
}
