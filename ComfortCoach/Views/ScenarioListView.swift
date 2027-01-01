import LeeoKit
import SwiftUI

struct ScenarioListView: View {
    @State private var selectedCategory: ScenarioCategory?
    @State private var practiceTarget: Scenario?
    @State private var writingCase = false
    @State private var writtenCase: Scenario?
    @AppStorage(LeeoPreview.key("case.custom")) private var customCasePreview = false

    private var filtered: [Scenario] {
        guard let selectedCategory else { return ScenarioLibrary.all }
        return ScenarioLibrary.all.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    categoryChips

                    ForEach(filtered) { scenario in
                        Button {
                            practiceTarget = scenario
                        } label: {
                            scenarioRow(scenario)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .readableColumn()
                .padding(.bottom, 24)
            }
            .background(Theme.canvas)
            .navigationTitle("사례 \(ScenarioLibrary.all.count)개")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if customCasePreview {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("내 상황으로 연습하기", systemImage: "square.and.pencil") { writingCase = true }
                    }
                }
            }
            .sheet(isPresented: $writingCase, onDismiss: {
                practiceTarget = writtenCase
                writtenCase = nil
            }) {
                CustomCaseView { writtenCase = $0 }
            }
            .sheet(item: $practiceTarget) { scenario in
                PracticeView(presetScenario: scenario)
            }
        }
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: String(localized: "전체"), isSelected: selectedCategory == nil, symbol: "square.grid.2x2") {
                    selectedCategory = nil
                }
                ForEach(ScenarioCategory.allCases) { category in
                    chip(title: category.label,
                         isSelected: selectedCategory == category,
                         symbol: category.symbolName) {
                        selectedCategory = selectedCategory == category ? nil : category
                    }
                }
            }
            .padding(.vertical, 4)
        }
        .scrollClipDisabled()
    }

    private func chip(title: String, isSelected: Bool, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.body.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isSelected ? Color.accentColor : Theme.card,
                    in: Capsule()
                )
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }

    private func scenarioRow(_ scenario: Scenario) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(scenario.category.label, systemImage: scenario.category.symbolName)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                Spacer()
                DifficultyBadge(difficulty: scenario.difficulty)
            }
            Text(scenario.title)
                .font(.headline)
                .multilineTextAlignment(.leading)
            Text(scenario.relationship)
                .font(.body)
                .foregroundStyle(Theme.muted)
            Text("\u{201C}\(scenario.utterance)\u{201D}")
                .font(.body)
                .foregroundStyle(Theme.muted)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .cardSurface(padding: 16)
    }
}

#Preview {
    ScenarioListView()
        .modelContainer(for: Attempt.self, inMemory: true)
}
