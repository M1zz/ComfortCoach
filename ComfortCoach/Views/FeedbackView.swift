import SwiftUI

struct FeedbackView: View {
    let evaluation: Evaluation
    let scenario: Scenario
    var onRetry: (() -> Void)?
    var onNext: (() -> Void)?

    var body: some View {
        VStack(spacing: 18) {
            summaryCard
            scoreCard
            transcriptCard
            if !evaluation.hits.isEmpty { signalsCard }
            oneChangeCard
            if let rewrite = evaluation.suggestedRewrite { rewriteCard(rewrite) }
            if onRetry != nil || onNext != nil { actionRow }
            disclaimer
        }
    }

    // MARK: - Cards

    private var summaryCard: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(evaluation.gradeTint.opacity(0.18), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: CGFloat(evaluation.overall) / 100)
                    .stroke(evaluation.gradeTint, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text("\(evaluation.overall)")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .contentTransition(.numericText())
                    Text("점")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 128, height: 128)

            Text(evaluation.grade)
                .font(.title3.weight(.semibold))
                .foregroundStyle(evaluation.gradeTint)

            Text(evaluation.verdict)
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardSurface(padding: 22)
    }

    private var scoreCard: some View {
        VStack(spacing: 14) {
            ForEach(ScoreAxis.allCases) { axis in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(axis.label)
                            .font(.subheadline.weight(.semibold))
                        Text(axis.question)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(evaluation.score(for: axis))")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(axis.tint.opacity(0.15))
                            Capsule()
                                .fill(axis.tint)
                                .frame(width: proxy.size.width * CGFloat(evaluation.score(for: axis)) / 100)
                        }
                    }
                    .frame(height: 8)
                }
            }
        }
        .cardSurface()
    }

    private var transcriptCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("당신이 한 말")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(evaluation.wordCount)단어")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(TranscriptHighlighter.attributed(evaluation.transcript, hits: evaluation.hits))
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

            if !evaluation.hits.isEmpty {
                HStack(spacing: 14) {
                    legendDot(color: Theme.good, label: "도움이 된 표현")
                    legendDot(color: Theme.poor, label: "걸리는 표현")
                }
                .padding(.top, 2)
            }
        }
        .cardSurface()
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color.opacity(0.35)).frame(width: 9, height: 9)
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
    }

    private var signalsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("짚어볼 부분")
                .font(.subheadline.weight(.semibold))

            ForEach(groupedSignals, id: \.signal) { group in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: group.signal.symbolName)
                            .foregroundStyle(group.signal.isHelpful ? Theme.good : Theme.poor)
                        Text(group.signal.label)
                            .font(.callout.weight(.semibold))
                        Spacer()
                        Text(group.texts.map { "\u{201C}\($0)\u{201D}" }.joined(separator: " "))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.head)
                    }
                    Text(group.signal.explanation)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let rewrite = group.rewrite {
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName: "arrow.turn.down.right")
                                .font(.caption)
                            Text("\u{201C}\(rewrite)\u{201D}")
                                .font(.footnote.weight(.medium))
                        }
                        .foregroundStyle(Theme.respect)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .cardSurface()
    }

    private var oneChangeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("딱 하나만 바꾼다면", systemImage: "target")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.respect)
            Text(evaluation.oneChange)
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardSurface()
    }

    private func rewriteCard(_ rewrite: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("이렇게 말했다면", systemImage: "text.bubble")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("\u{201C}\(rewrite)\u{201D}")
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
        }
        .cardSurface()
    }

    private var actionRow: some View {
        HStack(spacing: 12) {
            if let onRetry {
                Button {
                    onRetry()
                } label: {
                    Label("다시 말하기", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
            }
            if let onNext {
                Button {
                    onNext()
                } label: {
                    Label("다음 사례", systemImage: "arrow.right")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    private var disclaimer: some View {
        Text("이 점수는 표현 패턴을 기준으로 한 참고용 피드백입니다. 말투, 표정, 침묵, 두 사람의 관계 같은 실제로 중요한 요소는 측정하지 못합니다. 점수를 올리는 것보다 상대를 보는 게 먼저입니다.")
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 8)
    }

    // MARK: - Grouping

    private struct SignalGroup {
        let signal: Signal
        let texts: [String]
        let rewrite: String?
    }

    private var groupedSignals: [SignalGroup] {
        var order: [Signal] = []
        var buckets: [Signal: [SignalHit]] = [:]
        for hit in evaluation.hits {
            if buckets[hit.signal] == nil { order.append(hit.signal) }
            buckets[hit.signal, default: []].append(hit)
        }
        // Mistakes first — that is what the user came here to find.
        let sorted = order.sorted { lhs, rhs in
            if lhs.isHelpful != rhs.isHelpful { return !lhs.isHelpful }
            return false
        }
        return sorted.map { signal in
            let hits = buckets[signal] ?? []
            return SignalGroup(
                signal: signal,
                texts: hits.map(\.matchedText),
                rewrite: hits.compactMap(\.rewrite).first
            )
        }
    }
}

enum TranscriptHighlighter {
    static func attributed(_ text: String, hits: [SignalHit]) -> AttributedString {
        let characters = Array(text)
        var result = AttributedString()
        var cursor = 0

        for hit in hits.sorted(by: { $0.range.lowerBound < $1.range.lowerBound }) {
            guard hit.range.lowerBound >= cursor,
                  hit.range.upperBound <= characters.count else { continue }

            if cursor < hit.range.lowerBound {
                result += AttributedString(String(characters[cursor..<hit.range.lowerBound]))
            }

            var piece = AttributedString(String(characters[hit.range.lowerBound..<hit.range.upperBound]))
            let tint = hit.signal.isHelpful ? Theme.good : Theme.poor
            piece.backgroundColor = tint.opacity(0.22)
            piece.foregroundColor = tint
            result += piece

            cursor = hit.range.upperBound
        }

        if cursor < characters.count {
            result += AttributedString(String(characters[cursor...]))
        }
        return result
    }
}

#Preview {
    let scenario = ScenarioLibrary.all[0]
    let evaluation = ComfortEvaluator.evaluate(
        transcript: "야 울지 마. 괜찮아질 거야. 나도 예전에 강아지 보냈는데 그냥 시간이 약이더라. 빨리 잊어버려.",
        scenario: scenario
    )
    return ScrollView {
        FeedbackView(evaluation: evaluation, scenario: scenario)
            .padding(16)
    }
    .background(Theme.canvas)
}
