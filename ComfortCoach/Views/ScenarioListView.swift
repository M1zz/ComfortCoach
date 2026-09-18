import SwiftUI

struct ScenarioListView: View {
    @State private var selectedCategory: ScenarioCategory?
    @State private var practiceTarget: Scenario?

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
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .background(Theme.canvas)
            .navigationTitle("사례 \(ScenarioLibrary.all.count)개")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $practiceTarget) { scenario in
                PracticeView(presetScenario: scenario)
            }
        }
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "전체", isSelected: selectedCategory == nil, symbol: "square.grid.2x2") {
                    selectedCategory = nil
                }
                ForEach(ScenarioCategory.allCases) { category in
                    chip(title: category.rawValue,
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
                .font(.subheadline.weight(.medium))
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
                Label(scenario.category.rawValue, systemImage: scenario.category.symbolName)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                DifficultyBadge(difficulty: scenario.difficulty)
            }
            Text(scenario.title)
                .font(.headline)
                .multilineTextAlignment(.leading)
            Text(scenario.relationship)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\u{201C}\(scenario.utterance)\u{201D}")
                .font(.footnote)
                .foregroundStyle(.secondary)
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
