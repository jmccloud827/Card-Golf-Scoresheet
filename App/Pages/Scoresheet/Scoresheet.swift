import SFSafeSymbols
import SwiftUI

private struct TopBarHeightPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct Scoresheet: View {
    @Environment(\.dismiss) private var dismiss

    @Bindable var card: Card

    @State private var showConfirmFinishDialog = false
    @State private var viewMode: ViewMode = .byHole
    @State private var holeIndex = 0
    @State private var topBarHeight: CGFloat = 0
    @FocusState private var scorePosition: ScorePosition?

    private enum ViewMode: String, CaseIterable {
        case byHole = "By Hole"
        case grid = "Grid"
    }

    private var hand: Card.Hand {
        card.hands[holeIndex]
    }

    private var focusedScore: Card.Hand.Score? {
        guard let scorePosition, card.hands.indices.contains(scorePosition.hole) else {
            return nil
        }
        let scores = card.hands[scorePosition.hole].scores
        return scores.indices.contains(scorePosition.player) ? scores[scorePosition.player] : nil
    }

    private var previousPosition: ScorePosition? {
        scorePosition?.previous(holes: card.hands.count, players: card.players.count)
    }

    private var nextPosition: ScorePosition? {
        scorePosition?.next(holes: card.hands.count, players: card.players.count)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Group {
                switch viewMode {
                case .grid:
                    gridScoreView

                case .byHole:
                    RoundByRoundView(card: card, holeIndex: $holeIndex, topInset: topBarHeight)
                }
            }
            .animation(nil, value: viewMode)

            topBar
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .onPreferenceChange(TopBarHeightPreferenceKey.self) { topBarHeight = $0 }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button {
                    dismiss()
                } label: {
                    Label("Close", systemSymbol: .xmark)
                }
            }

            ToolbarItem(placement: .principal) {
                Picker("View", selection: $viewMode) {
                    ForEach(ViewMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 180)
            }

            if viewMode == .grid {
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
                }

                ToolbarItemGroup(placement: .keyboard) {
                    Button {
                        if let value = focusedScore?.value {
                            focusedScore?.value = value * -1
                        }
                    } label: {
                        if (focusedScore?.value ?? 0) < 0 {
                            Label("Positive", systemSymbol: .plus)
                        } else {
                            Label("Negative", systemSymbol: .minus)
                        }
                    }
                    .disabled(focusedScore?.value == nil)

                    Spacer()

                    Button {
                        scorePosition = nil
                    } label: {
                        Label("Dismiss Keyboard", systemSymbol: .keyboardChevronCompactDown)
                    }
                }
            }

            ToolbarItem {
                if card.finished == nil {
                    Button {
                        showConfirmFinishDialog = true
                    } label: {
                        Label("Mark as finished", systemSymbol: .checkmark)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.green)
                    .confirmationDialog("Are you sure you want to finish this card?", isPresented: $showConfirmFinishDialog, titleVisibility: .visible) {
                        Button("Yes, I'm done", role: .destructive) {
                            card.markAsFinished()
                        }
                    }
                }
            }
        }
        .navigationTitle(card.name)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }

    private var topBar: some View {
        Group {
            if viewMode == .byHole {
                holeHeader
                    .padding(.top, 8)
            }
        }
        .background {
            GeometryReader { proxy in
                Color.clear.preference(key: TopBarHeightPreferenceKey.self, value: proxy.size.height)
            }
        }
    }

    private var holeHeader: some View {
        GlassEffectContainer {
            HStack {
                Button {
                    goToPreviousHole()
                } label: {
                    Label("Previous Hole", systemSymbol: .chevronLeft)
                        .labelStyle(.iconOnly)
                        .font(.headline)
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.glass)
                .disabled(holeIndex == 0)

                Spacer()

                VStack(spacing: 2) {
                    Text("Hole \(hand.number)")
                        .font(.title2.bold())
                        .contentTransition(.numericText(value: Double(hand.number)))

                    Text("of \(card.hands.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    goToNextHole()
                } label: {
                    Label("Next Hole", systemSymbol: .chevronRight)
                        .labelStyle(.iconOnly)
                        .font(.headline)
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.glass)
                .disabled(holeIndex == card.hands.count - 1)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .glassEffect(.regular, in: .rect(cornerRadius: 24))
        }
        .padding(.horizontal)
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 20)
            .onEnded { value in
                if value.translation.width < 0 {
                    goToNextHole()
                } else {
                    goToPreviousHole()
                }
            })
    }

    private func goToPreviousHole() {
        withAnimation {
            holeIndex = max(0, holeIndex - 1)
        }
    }

    private func goToNextHole() {
        withAnimation {
            holeIndex = min(card.hands.count - 1, holeIndex + 1)
        }
    }

    private var gridScoreView: some View {
        GeometryReader { proxy in
            ScrollView([.vertical, .horizontal]) {
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    playersHeader

                    scores

                    GridRule(emphasized: true)

                    ResultsRow(label: "Final",
                               scores: card.players.map { card.getTotal(for: $0) },
                               tint: .accentColor,
                               emphasized: true,
                               scorePosition: scorePosition)
                }
                // Every cell's HStack ends in a Spacer(minLength: 0), which makes Grid itself
                // report as flexible. Without fixedSize it would stretch to fill minWidth below
                // instead of staying at its natural size and letting frame(minWidth:) center it.
                .fixedSize(horizontal: true, vertical: false)
                .scoreCardStyle()
                .frame(minWidth: proxy.size.width)
                .padding()
            }
            .defaultScrollAnchor(.topLeading)
            .safeAreaPadding(.top, topBarHeight)
        }
    }

    private var playersHeader: some View {
        GridRow {
            HStack(spacing: 0) {
                GridColumnRule()

                Spacer(minLength: 0)

                GridColumnRule()
            }
            .background(Color.secondary.opacity(0.05))

            ForEach(card.players.enumerated(), id: \.element.id) { index, player in
                HStack(spacing: 0) {
                    Spacer(minLength: 0)

                    PlayerLabel(player: player, size: 50)
                        .vertical()
                        .padding(.horizontal, 5)
                        .padding(.vertical, 5)

                    GridColumnRule()
                }
                .background {
                    Color.secondary.opacity(0.05)

                    if scorePosition?.player == index {
                        Color.secondary.opacity(0.25)
                    }
                }
            }
        }
    }

    private var scores: some View {
        ForEach($card.hands, id: \.wrappedValue.number) { $hand in
            GridRule(emphasized: $hand.wrappedValue.number == 1)

            HandRow(hand: $hand, scorePosition: $scorePosition)

            if $hand.wrappedValue.number.isMultiple(of: 9) {
                GridRule(emphasized: true)

                ResultsRow(label: $hand.wrappedValue.number.isMultiple(of: 18) ? "Back" : "Front",
                           scores: card.players.map { $hand.wrappedValue.number.isMultiple(of: 18) ? card.getBack9(for: $0) : card.getFront9(for: $0) },
                           tint: .secondary,
                           emphasized: false,
                           scorePosition: scorePosition)
            }
        }
    }
}

#Preview {
    NavigationStack {
        Scoresheet(card: .example)
    }
}

extension Card {
    static let example = Card(name: "New Card", players: Card_Golf_Scoresheet.Player.examples)
}
