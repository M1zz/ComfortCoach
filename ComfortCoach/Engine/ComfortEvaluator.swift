import Foundation

/// Scores a response against the phrase rules.
///
/// This is a deliberately transparent heuristic, not a model. Every point it
/// gives or takes maps to a phrase the user can see highlighted, which is what
/// makes the feedback teachable. It will miss sarcasm, tone and timing — the
/// app says so out loud rather than pretending otherwise.
enum ComfortEvaluator {

    static func evaluate(transcript rawTranscript: String, scenario: Scenario,
                         language: PracticeLanguage = .current) -> Evaluation {
        let transcript = rawTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = NormalizedText(transcript, language: language)
        let wordCount = transcript
            .split(whereSeparator: { $0.isWhitespace })
            .filter { !$0.isEmpty }
            .count

        let hits = collectHits(in: normalized, language: language)
        var totals: [Signal: Int] = [:]
        for hit in hits {
            totals[hit.signal, default: 0] += hit.weight
        }

        let v = totals[.validation] ?? 0
        let c = totals[.curiosity] ?? 0
        let p = totals[.presence] ?? 0
        let u = totals[.ownUncertainty] ?? 0
        let m = totals[.minimizing] ?? 0
        let j = totals[.judging] ?? 0
        let a = totals[.advising] ?? 0
        let h = totals[.hijacking] ?? 0
        let s = totals[.shuttingDown] ?? 0

        var warmth = 38
            + min(v, 6) * 11
            + min(c, 4) * 4
            + min(u, 2) * 7
            - min(m, 6) * 10
            - min(s, 6) * 7
            - min(h, 4) * 5

        var respect = 90
            + min(v, 4) * 2
            - min(j, 6) * 13
            - min(a, 6) * 8
            - min(s, 6) * 5

        var togetherness = 48
            + min(p, 6) * 9
            + min(c, 4) * 6
            - min(h, 6) * 13
            - min(a, 4) * 3

        // A two-word answer cannot comfort anyone, however clean it is.
        if wordCount < 3 {
            warmth = Int(Double(warmth) * 0.45)
            respect = Int(Double(respect) * 0.7)
            togetherness = Int(Double(togetherness) * 0.35)
        } else if wordCount < 6 {
            warmth = Int(Double(warmth) * 0.8)
            togetherness = Int(Double(togetherness) * 0.75)
        }

        // Talking a lot is its own failure mode.
        if wordCount > 90 {
            togetherness -= 12
            respect -= 6
        }

        warmth = clamp(warmth)
        respect = clamp(respect)
        togetherness = clamp(togetherness)

        let evaluationDraft = Evaluation(
            transcript: transcript,
            warmth: warmth,
            respect: respect,
            togetherness: togetherness,
            hits: hits,
            wordCount: wordCount,
            verdict: "",
            oneChange: "",
            suggestedRewrite: nil
        )

        let verdict = makeVerdict(totals: totals, wordCount: wordCount)
        let oneChange = makeOneChange(totals: totals, wordCount: wordCount)
        let rewrite = evaluationDraft.overall < 75 ? scenario.modelAnswers.first : nil

        return Evaluation(
            transcript: transcript,
            warmth: warmth,
            respect: respect,
            togetherness: togetherness,
            hits: hits,
            wordCount: wordCount,
            verdict: verdict,
            oneChange: oneChange,
            suggestedRewrite: rewrite
        )
    }

    // MARK: - Matching

    private static func collectHits(in normalized: NormalizedText, language: PracticeLanguage) -> [SignalHit] {
        guard !normalized.isEmpty else { return [] }

        // `span` is the match length in the *stripped* text; the original range
        // includes spaces, so comparing that would let a loose long match beat a
        // tight strong one.
        var candidates: [(hit: SignalHit, weight: Int, span: Int)] = []

        for pattern in language.literalRules {
            for keyword in pattern.keywords {
                for range in normalized.occurrences(of: keyword) {
                    if !pattern.cancelIfFollowedBy.isEmpty {
                        let tail = normalized.text(after: range)
                        if pattern.cancelIfFollowedBy.contains(where: { tail.contains($0) }) { continue }
                    }
                    if !pattern.cancelIfPrecededBy.isEmpty {
                        let head = normalized.text(before: range)
                        if pattern.cancelIfPrecededBy.contains(where: { head.contains($0) }) { continue }
                    }
                    guard let originalRange = normalized.originalRange(forStripped: range) else { continue }
                    let hit = SignalHit(
                        signal: pattern.signal,
                        weight: pattern.weight,
                        matchedText: normalized.originalSubstring(forStripped: range),
                        range: originalRange,
                        rewrite: pattern.rewrite
                    )
                    candidates.append((hit, pattern.weight, range.count))
                }
            }
        }

        for pattern in language.proximityRules {
            for stem in pattern.stems {
                for stemRange in normalized.occurrences(of: stem) {
                    guard let extended = normalized.extended(stemRange,
                                                             toNearestOf: pattern.followers,
                                                             within: pattern.maxGap),
                          let originalRange = normalized.originalRange(forStripped: extended)
                    else { continue }
                    let hit = SignalHit(
                        signal: pattern.signal,
                        weight: pattern.weight,
                        matchedText: normalized.originalSubstring(forStripped: extended),
                        range: originalRange,
                        rewrite: pattern.rewrite
                    )
                    candidates.append((hit, pattern.weight, extended.count))
                }
            }
        }

        // When two rules cover the same words the stronger signal wins, and only
        // then the longer match — "제일 서운했겠다" is 감정 인정, not a bare question.
        let sorted = candidates.sorted { lhs, rhs in
            if lhs.weight != rhs.weight { return lhs.weight > rhs.weight }
            return lhs.span > rhs.span
        }

        var accepted: [SignalHit] = []
        for candidate in sorted {
            let overlaps = accepted.contains { existing in
                existing.range.overlaps(candidate.hit.range)
            }
            if !overlaps { accepted.append(candidate.hit) }
        }

        return accepted.sorted { $0.range.lowerBound < $1.range.lowerBound }
    }

    private static func clamp(_ value: Int) -> Int { max(0, min(100, value)) }

    // MARK: - Wording

    private static func makeVerdict(totals: [Signal: Int], wordCount: Int) -> String {
        if wordCount < 3 {
            return String(localized: "너무 짧습니다. 짧은 말이 나쁜 건 아니지만, 이 정도로는 상대가 혼자라는 느낌을 벗어나기 어렵습니다.")
        }
        if (totals[.shuttingDown] ?? 0) > 0 {
            return String(localized: "감정 표현을 멈추게 하는 말이 들어 있습니다. 다른 부분이 아무리 좋아도 이 한마디가 대화를 닫습니다.")
        }
        if (totals[.judging] ?? 0) > 0 {
            return String(localized: "판단이 섞였습니다. 위로를 구하러 온 사람은 여기서 방어를 시작합니다.")
        }
        if (totals[.minimizing] ?? 0) >= 4 {
            return String(localized: "고통을 건너뛰고 결말부터 말했습니다. 의도는 위로인데 전달은 부정에 가깝습니다.")
        }
        if (totals[.hijacking] ?? 0) > 0 {
            return String(localized: "이야기의 주인공이 중간에 바뀌었습니다. 공감하려고 꺼낸 내 경험이 자리를 차지했습니다.")
        }
        if (totals[.advising] ?? 0) >= 4 && (totals[.validation] ?? 0) == 0 {
            return String(localized: "듣기 없이 바로 해결로 넘어갔습니다. 조언은 허락을 받은 뒤에 훨씬 잘 먹힙니다.")
        }
        if (totals[.validation] ?? 0) == 0 {
            return String(localized: "나쁜 말은 없지만, 감정을 인정하는 문장이 한 줄도 없습니다. 위로의 뼈대가 빠진 상태입니다.")
        }
        if (totals[.validation] ?? 0) > 0 && (totals[.presence] ?? 0) > 0 {
            return String(localized: "감정을 인정하고 곁에 있겠다는 말까지 닿았습니다. 위로의 기본형이 갖춰졌습니다.")
        }
        return String(localized: "감정을 알아준 부분이 있습니다. 여기에 한 가지만 더 얹으면 충분합니다.")
    }

    private static func makeOneChange(totals: [Signal: Int], wordCount: Int) -> String {
        if (totals[.shuttingDown] ?? 0) > 0 {
            return String(localized: "울지 마, 그만해 같은 말을 빼세요. 대신 \"울어도 돼\" 한마디면 충분합니다.")
        }
        if (totals[.judging] ?? 0) > 0 {
            return String(localized: "\"왜 그랬어\"를 \"어떻게 하다 그렇게 됐어?\"로 바꾸세요. 같은 질문인데 한쪽만 심문처럼 들립니다.")
        }
        if (totals[.minimizing] ?? 0) > 0 {
            return String(localized: "\"괜찮아질 거야\"를 \"지금은 안 괜찮은 게 당연해\"로 바꾸세요. 미래 대신 현재를 말해주는 겁니다.")
        }
        if (totals[.hijacking] ?? 0) > 0 {
            return String(localized: "내 경험은 한 문장으로 줄이고 바로 되돌리세요. \"…그래서 네 얘기 더 듣고 싶어.\"")
        }
        if (totals[.advising] ?? 0) > 0 && (totals[.validation] ?? 0) == 0 {
            return String(localized: "조언 전에 한 번 물어보세요. \"그냥 들어주면 될까, 아니면 같이 방법 생각해볼까?\"")
        }
        if (totals[.validation] ?? 0) == 0 {
            return String(localized: "상대의 감정에 이름을 붙여 되돌려주세요. \"…그게 제일 서운했던 거네.\" 이 한 문장이 대화의 절반입니다.")
        }
        if wordCount < 6 {
            return String(localized: "한 문장만 더 붙여보세요. 감정을 알아준 다음에 오는 짧은 침묵도 위로지만, 말이 너무 적으면 회피로 읽힙니다.")
        }
        if (totals[.presence] ?? 0) == 0 {
            return String(localized: "끝에 구체적인 제안을 하나 붙이세요. \"필요하면 연락해\"가 아니라 \"내일 저녁에 밥 사러 갈게\"처럼요.")
        }
        if (totals[.curiosity] ?? 0) == 0 {
            return String(localized: "열린 질문을 하나 넣어보세요. \"어느 부분이 제일 힘들어?\" 정도면 상대가 계속 말할 수 있습니다.")
        }
        return String(localized: "지금 방식을 유지하세요. 다음엔 더 어려운 난이도에서 같은 균형을 낼 수 있는지 확인해보면 좋겠습니다.")
    }
}
