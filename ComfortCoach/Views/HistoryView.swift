import Charts
import SwiftData
import SwiftUI

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Attempt.createdAt, order: .reverse) private var attempts: [Attempt]

    var body: some View {
        NavigationStack {
            Group {
                if attempts.isEmpty {
                    ContentUnavailableView(
                        "아직 연습 기록이 없습니다",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("연습 탭에서 사례 하나에 답해보면 여기에 쌓입니다.")
                    )
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            trendCard
                            habitCard
                            ForEach(attempts) { attempt in
                                NavigationLink {
                                    AttemptDetailView(attempt: attempt)
                                } label: {
                                    attemptRow(attempt)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .readableColumn()
                        .padding(.bottom, 24)
                    }
                    .background(Theme.canvas)
                }
            }
            .navigationTitle("기록")
            .toolbar {
                if !attempts.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button("전체 삭제", systemImage: "trash", role: .destructive) {
                                deleteAll()
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
        }
    }

    // MARK: - Cards

    private var recent: [Attempt] { Array(attempts.prefix(20).reversed()) }

    private var trendCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("최근 흐름")
                .font(.body.weight(.semibold))
            if recent.count > 1 { trendChart }

            HStack(spacing: 8) {
                statColumn(String(localized: "평균"), value: average(\.overall))
                statColumn(String(localized: "따뜻함"), value: average(\.warmth), tint: Theme.warmth)
                statColumn(String(localized: "존중"), value: average(\.respect), tint: Theme.respect)
                statColumn(String(localized: "함께함"), value: average(\.togetherness), tint: Theme.togetherness)
            }
        }
        .cardSurface()
    }

    private var trendChart: some View {
        Chart {
            ForEach(Array(recent.enumerated()), id: \.element.id) { index, attempt in
                LineMark(
                    x: .value("회차", index + 1),
                    y: .value("점수", attempt.overall)
                )
                .interpolationMethod(.monotone)
                .foregroundStyle(Color.accentColor)

                PointMark(
                    x: .value("회차", index + 1),
                    y: .value("점수", attempt.overall)
                )
                .foregroundStyle(Theme.tint(forScore: attempt.overall))
            }
        }
        .chartYScale(domain: 0...100)
        .frame(height: 150)
    }

    private var habitCard: some View {
        let counts = harmfulCounts()
        return VStack(alignment: .leading, spacing: 10) {
            Text("반복되는 습관")
                .font(.body.weight(.semibold))
            if counts.isEmpty {
                Text("지금까지 걸린 표현이 없습니다. 더 어려운 난이도로 올려보세요.")
                    .font(.body)
                    .foregroundStyle(Theme.muted)
            } else {
                ForEach(Array(counts.prefix(4))) { entry in
                    HStack(spacing: 10) {
                        Image(systemName: entry.signal.symbolName)
                            .foregroundStyle(Theme.poor)
                            .frame(width: 22)
                        Text(entry.signal.label)
                            .font(.body)
                        Spacer()
                        Text("\(entry.count)회")
                            .font(.body.monospacedDigit())
                            .foregroundStyle(Theme.muted)
                    }
                }
                Text("가장 자주 걸리는 표현 하나만 의식해도 점수보다 실제 대화가 먼저 달라집니다.")
                    .font(.body)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, 2)
            }
        }
        .cardSurface()
    }

    private func attemptRow(_ attempt: Attempt) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Theme.tint(forScore: attempt.overall).opacity(0.15))
                Text("\(attempt.overall)")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(Theme.tint(forScore: attempt.overall))
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 4) {
                Text(attempt.scenarioTitle)
                    .font(.body.weight(.medium))
                    .lineLimit(1)
                Text(attempt.transcript)
                    .font(.body)
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                Text(attempt.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.body)
                    .foregroundStyle(Theme.muted)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.body)
                .foregroundStyle(Theme.muted)
        }
        .cardSurface(padding: 14)
    }

    private func statColumn(_ title: String, value: Int, tint: Color = .primary) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.headline.monospacedDigit())
                .foregroundStyle(tint)
            Text(title)
                .font(.body)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Aggregates

    private func average(_ keyPath: KeyPath<Attempt, Int>) -> Int {
        guard !attempts.isEmpty else { return 0 }
        let total = attempts.reduce(0) { $0 + $1[keyPath: keyPath] }
        return total / attempts.count
    }

    private struct SignalCount: Identifiable {
        let signal: Signal
        let count: Int
        var id: String { signal.rawValue }
    }

    private func harmfulCounts() -> [SignalCount] {
        var counts: [Signal: Int] = [:]
        for attempt in attempts {
            guard let evaluation = attempt.evaluation else { continue }
            for hit in evaluation.harmfulHits {
                counts[hit.signal, default: 0] += 1
            }
        }
        return counts
            .map { SignalCount(signal: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    private func deleteAll() {
        for attempt in attempts { modelContext.delete(attempt) }
        try? modelContext.save()
    }
}

struct AttemptDetailView: View {
    let attempt: Attempt

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let scenario = ScenarioLibrary.scenario(withID: attempt.scenarioID) {
                    ScenarioCardView(scenario: scenario)
                } else {
                    Text("\u{201C}\(attempt.scenarioTitle)\u{201D}")
                        .font(.title3.weight(.medium))
                        .cardSurface()
                }
                if let evaluation = attempt.evaluation {
                    FeedbackView(evaluation: evaluation)
                } else {
                    Text(attempt.transcript)
                        .cardSurface()
                }
            }
            .readableColumn()
            .padding(.bottom, 32)
        }
        .background(Theme.canvas)
        .navigationTitle(attempt.createdAt.formatted(date: .abbreviated, time: .shortened))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: Attempt.self, inMemory: true)
}
