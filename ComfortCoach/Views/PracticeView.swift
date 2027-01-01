import LeeoKit
import SwiftData
import SwiftUI

struct PracticeView: View {
    /// When set from the 사례 tab, practice starts on this case instead of a random one.
    var presetScenario: Scenario?

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var scenario: Scenario = ScenarioLibrary.all[0]
    @State private var transcriber = SpeechTranscriber()
    @State private var editableTranscript: String = ""
    @State private var evaluation: Evaluation?
    @State private var showingModelAnswers = false
    @State private var showingSettings = false
    @State private var wasSpoken = true
    @State private var isTyping = false
    @State private var didLoad = false
    @FocusState private var typingFocused: Bool

    private var isEmbedded: Bool { presetScenario != nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    ScenarioCardView(scenario: scenario)

                    if let evaluation {
                        FeedbackView(
                            evaluation: evaluation,
                            onRetry: { resetForRetry() },
                            onNext: { loadNext() }
                        )
                    } else {
                        responseSection
                    }
                }
                .readableColumn()
                .padding(.bottom, 32)
            }
            .defaultScrollAnchor(StagedScreen.showsWords ? UnitPoint(x: 0.5, y: 0.52) : .top)
            .background(Theme.canvas)
            .navigationTitle("연습")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isEmbedded {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("닫기") { dismiss() }
                    }
                } else {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("설정", systemImage: "gearshape") { showingSettings = true }
                            .disabled(transcriber.isRecording)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            loadNext()
                        } label: {
                            Label("다른 사례", systemImage: "shuffle")
                        }
                        .disabled(transcriber.isRecording)
                    }
                }
            }
            .sheet(isPresented: $showingSettings) { SettingsView() }
            .sheet(isPresented: $showingModelAnswers) {
                ModelAnswerSheet(scenario: scenario)
            }
        }
        .onAppear {
            guard !didLoad else { return }
            didLoad = true
            scenario = presetScenario ?? StagedScreen.scenario ?? ScenarioLibrary.random()
            showingSettings = StagedScreen.opensSettings
            if let answer = StagedScreen.answer {
                editableTranscript = answer
                evaluateResponse()
            }
        }
        .onDisappear { transcriber.reset() }
    }

    // MARK: - Response

    @ViewBuilder
    private var responseSection: some View {
        VStack(spacing: 16) {
            RecordingPanel(
                transcriber: transcriber,
                isTyping: $isTyping,
                editableTranscript: $editableTranscript,
                typingFocused: $typingFocused,
                onToggleRecording: toggleRecording
            )

            if hasResponseText {
                Button {
                    evaluateResponse()
                } label: {
                    Label("이 말, 위로가 됐을까?", systemImage: "checkmark.seal")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .disabled(transcriber.isRecording)
            }

            if !scenario.isCustom {
                Button {
                    showingModelAnswers = true
                } label: {
                    Label("막히면 예시 보기", systemImage: "lightbulb")
                        .font(.body)
                }
                .buttonStyle(.plain)
                .foregroundStyle(Theme.muted)
                .padding(.top, 4)
            }
        }
    }

    private var currentText: String {
        let typed = editableTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        if !typed.isEmpty { return typed }
        return transcriber.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var hasResponseText: Bool { !currentText.isEmpty }

    // MARK: - Actions

    private func toggleRecording() {
        if transcriber.isRecording {
            transcriber.stop()
            editableTranscript = transcriber.transcript
            wasSpoken = true
        } else {
            editableTranscript = ""
            isTyping = false
            typingFocused = false
            wasSpoken = true
            Task { await transcriber.start() }
        }
    }

    private func evaluateResponse() {
        let text = currentText
        guard !text.isEmpty else { return }
        let result = ComfortEvaluator.evaluate(transcript: text, scenario: scenario)
        withAnimation(.snappy) { evaluation = result }

        let attempt = Attempt(scenario: scenario, evaluation: result, wasSpoken: wasSpoken && !isTyping)
        modelContext.insert(attempt)
        try? modelContext.save()

        LeeoAnalyticsCenter.track(.coreAction("practice"))
        if result.overall >= 70 { LeeoEngagement.shared.registerSignificantEvent() }
    }

    private func resetForRetry() {
        transcriber.reset()
        editableTranscript = ""
        isTyping = false
        withAnimation(.snappy) { evaluation = nil }
    }

    private func loadNext() {
        transcriber.reset()
        editableTranscript = ""
        isTyping = false
        withAnimation(.snappy) {
            evaluation = nil
            scenario = ScenarioLibrary.random(excluding: scenario.id)
        }
    }
}

// MARK: - Scenario card

struct ScenarioCardView: View {
    let scenario: Scenario

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Label(scenario.category.label, systemImage: scenario.category.symbolName)
                    .font(.body.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.accentColor.opacity(0.12), in: Capsule())
                if !scenario.isCustom { DifficultyBadge(difficulty: scenario.difficulty) }
                Spacer()
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(scenario.relationship)
                    .font(.body)
                    .foregroundStyle(Theme.muted)
                if !scenario.situation.isEmpty {
                    Text(scenario.situation)
                        .font(.body)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("상대가 이렇게 말합니다")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                Text("\u{201C}\(scenario.utterance)\u{201D}")
                    .font(.title3.weight(.medium))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .cardSurface()
    }
}

struct DifficultyBadge: View {
    let difficulty: Difficulty

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...3, id: \.self) { level in
                Circle()
                    .fill(level <= difficulty.rawValue ? Color.accentColor : Color.secondary.opacity(0.25))
                    .frame(width: 6, height: 6)
            }
            Text(difficulty.label)
                .font(.body)
                .foregroundStyle(Theme.muted)
                .padding(.leading, 4)
        }
    }
}

// MARK: - Recording panel

struct RecordingPanel: View {
    var transcriber: SpeechTranscriber
    @Binding var isTyping: Bool
    @Binding var editableTranscript: String
    @FocusState.Binding var typingFocused: Bool
    let onToggleRecording: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            if case .denied(let message) = transcriber.status {
                noticeRow(message, symbol: "exclamationmark.triangle")
            } else if case .failed(let message) = transcriber.status {
                noticeRow(message, symbol: "exclamationmark.triangle")
            }

            if !isTyping {
                WaveformView(level: transcriber.level, isActive: transcriber.isRecording)
                    .frame(height: 44)

                Button(action: onToggleRecording) {
                    ZStack {
                        Circle()
                            .fill(transcriber.isRecording ? Theme.poor : Color.accentColor)
                            .frame(width: 78, height: 78)
                        Image(systemName: transcriber.isRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(transcriber.isRecording ? "녹음 중지" : "녹음 시작")

                Text(transcriber.isRecording ? "듣고 있습니다. 끝나면 정지를 누르세요." : "그 사람 앞이라고 생각하고 소리 내어 말해보세요")
                    .multilineTextAlignment(.center)
                    .font(.body)
                    .foregroundStyle(Theme.muted)
            }

            if !transcriber.transcript.isEmpty || isTyping {
                VStack(alignment: .leading, spacing: 8) {
                    Text(isTyping ? "직접 입력" : "받아쓴 내용 (틀렸으면 고쳐도 됩니다)")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                    TextEditor(text: $editableTranscript)
                        .focused($typingFocused)
                        .frame(minHeight: 110)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(Theme.canvas, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }

            Button {
                if isTyping {
                    isTyping = false
                    typingFocused = false
                } else {
                    transcriber.reset()
                    isTyping = true
                    typingFocused = true
                }
            } label: {
                Label(isTyping ? "음성으로 연습하기" : "말하기 어려우면 직접 입력", systemImage: isTyping ? "mic" : "keyboard")
                    .font(.body)
            }
            .buttonStyle(.plain)
            .foregroundStyle(Theme.muted)
        }
        .cardSurface()
    }

    private func noticeRow(_ message: String, symbol: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: symbol)
            Text(message)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Theme.mixed)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct WaveformView: View {
    let level: Double
    let isActive: Bool

    private let barCount = 21

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<barCount, id: \.self) { index in
                let distance = abs(Double(index) - Double(barCount - 1) / 2) / (Double(barCount - 1) / 2)
                let falloff = 1 - distance * 0.65
                let height = isActive
                    ? max(4, level * 40 * falloff * Double.random(in: 0.7...1.15))
                    : 4
                Capsule()
                    .fill(isActive ? Color.accentColor : Color.secondary.opacity(0.25))
                    .frame(width: 4, height: height)
            }
        }
        .animation(.easeOut(duration: 0.12), value: level)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Model answers

struct ModelAnswerSheet: View {
    let scenario: Scenario
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(scenario.trap)
                        .font(.body)
                } header: {
                    Text("이 사례의 함정")
                }

                Section {
                    ForEach(Array(scenario.modelAnswers.enumerated()), id: \.offset) { _, answer in
                        Text("\u{201C}\(answer)\u{201D}")
                            .font(.body)
                            .padding(.vertical, 4)
                    }
                } header: {
                    Text("이렇게 말할 수도 있습니다")
                } footer: {
                    Text("정답은 아닙니다. 상대와의 관계, 말투, 타이밍에 따라 더 나은 말이 얼마든지 있습니다.")
                }

                Section {
                    ForEach(scenario.focusPoints, id: \.self) { point in
                        Label(point, systemImage: "checkmark.circle")
                            .font(.body)
                    }
                } header: {
                    Text("이번에 볼 것")
                }
            }
            .navigationTitle("힌트")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("닫기") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    PracticeView()
        .modelContainer(for: Attempt.self, inMemory: true)
}
