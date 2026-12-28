import Charts
import SFSafeSymbols
import SwiftData
import SwiftUI

struct PlayerDetails: View {
    @Environment(\.dismiss) private var dismiss

    let player: Player

    var body: some View {
        List {
            PlayerLabelEditor(player: player)

            if player.scoreHistory.count >= 2 {
                Section("Trend") {
                    ScoreTrendChart(history: player.scoreHistory)
                        .padding(.vertical, 4)
                }
            }

            if !player.completedCards.isEmpty {
                Section("Stats") {
                    LabeledContent {
                        Text(player.cardsPlayed, format: .number)
                            .fontWeight(.medium)
                            .monospacedDigit()
                    } label: {
                        Label("Cards Played", systemSymbol: .flagPatternCheckered)
                            .foregroundStyle(.secondary)
                    }

                    LabeledContent {
                        HStack(spacing: 4) {
                            Text(player.wins, format: .number)

                            Text("(\(player.winRate.formatted(.percent.precision(.fractionLength(0)))))")
                                .foregroundStyle(.secondary)
                        }
                        .fontWeight(.medium)
                        .monospacedDigit()
                    } label: {
                        Label("Wins", systemSymbol: .trophyFill)
                            .foregroundStyle(.secondary)
                    }

                    if let averageScore = player.averageScore {
                        LabeledContent {
                            Text(averageScore, format: .number.precision(.fractionLength(2)))
                                .fontWeight(.medium)
                                .monospacedDigit()
                        } label: {
                            Label("Average Score", systemSymbol: .chartBarFill)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if let bestScore = player.bestScore {
                        LabeledContent {
                            Text(bestScore, format: .number)
                                .fontWeight(.semibold)
                                .monospacedDigit()
                                .foregroundStyle(.green)
                        } label: {
                            Label("Best Card", systemSymbol: .arrowDownCircleFill)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if let worstScore = player.worstScore {
                        LabeledContent {
                            Text(worstScore, format: .number)
                                .fontWeight(.semibold)
                                .monospacedDigit()
                                .foregroundStyle(.orange)
                        } label: {
                            Label("Worst Card", systemSymbol: .arrowUpCircleFill)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if let bestHole = player.bestHole {
                        LabeledContent {
                            Text(bestHole, format: .number)
                                .fontWeight(.semibold)
                                .monospacedDigit()
                                .foregroundStyle(.green)
                        } label: {
                            Label("Best Hole", systemSymbol: .target)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            } else {
                Section {
                    ContentUnavailableView("No Stats Yet",
                                           systemSymbol: .chartBar,
                                           description: Text("Finish a card with this player to see their stats here."))
                        .listRowInsets(.init())
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(player.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ScoreTrendChart: View {
    let history: [Player.ScorePoint]

    @State private var selectedDate: Date?

    private let tooltipBackground = Color(uiColor: .secondarySystemGroupedBackground)
    private let tooltipBorder = Color(uiColor: .separator)
    private let tooltipTextColor = Color.primary

    private var selectedPoint: Player.ScorePoint? {
        guard let selectedDate else {
            return nil
        }
        return history.min { first, second in
            abs(first.date.timeIntervalSince(selectedDate)) < abs(second.date.timeIntervalSince(selectedDate))
        }
    }

    private var yAxisDomain: ClosedRange<Int> {
        let scores = history.map(\.score)
        let minScore = scores.min() ?? 0
        let maxScore = scores.max() ?? 0
        let padding = max(10, (maxScore - minScore) / 5)
        return (minScore - padding) ... (maxScore + padding)
    }

    var body: some View {
        Chart(history) { point in
            LineMark(x: .value("Date", point.date),
                     y: .value("Score", point.score))
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .interpolationMethod(.catmullRom)
                .foregroundStyle(.accent)

            PointMark(x: .value("Date", point.date),
                      y: .value("Score", point.score))
                .symbolSize(point.id == history.last?.id ? 90 : 40)
                .foregroundStyle(.accent)

            if point.id == history.last?.id {
                PointMark(x: .value("Date", point.date),
                          y: .value("Score", point.score))
                    .symbolSize(0)
                    .annotation(position: .top) {
                        Text(point.score, format: .number)
                            .font(.caption.bold())
                            .monospacedDigit()
                    }
            }

            if let selectedPoint, selectedPoint.id == point.id {
                RuleMark(x: .value("Date", selectedPoint.date))
                    .lineStyle(StrokeStyle(lineWidth: 1))
                    .foregroundStyle(.secondary)
                    .annotation(position: .top,
                                overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                        VStack(spacing: 2) {
                            Text(selectedPoint.score, format: .number)
                                .font(.caption.bold())
                                .monospacedDigit()
                                .foregroundStyle(tooltipTextColor)
                            Text(selectedPoint.date, format: .dateTime.month().day())
                                .font(.caption2)
                                .foregroundStyle(tooltipTextColor.opacity(0.6))
                        }
                        .padding(6)
                        .background(tooltipBackground, in: RoundedRectangle(cornerRadius: 6))
                        .overlay {
                            RoundedRectangle(cornerRadius: 6)
                                .strokeBorder(tooltipBorder, lineWidth: 0.5)
                        }
                        .shadow(color: .black.opacity(0.2), radius: 3, y: 1)
                    }
            }
        }
        .frame(height: 160)
        .chartYScale(domain: yAxisDomain)
        .chartXSelection(value: $selectedDate)
        .chartYAxis {
            AxisMarks(position: .leading)
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 3))
        }
    }
}

#Preview {
    NavigationStack {
        PlayerDetails(player: .example1)
    }
    .modelContainer(.previewContainer)
}

#Preview("No Stats Yet") {
    NavigationStack {
        PlayerDetails(player: Player(name: "New Player"))
    }
    .modelContainer(.emptyPreviewContainer)
}
