import SwiftUI

struct CustomCaseView: View {
    let onStart: (Scenario) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var relationship = ""
    @State private var utterance = ""
    @State private var category = ScenarioCategory.vague

    private var scenario: Scenario? {
        .custom(relationship: relationship, utterance: utterance, category: category)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("누구인가요?") {
                    TextField("예: 오래된 친구", text: $relationship)
                }
                Section("그 사람이 한 말") {
                    TextField("들은 말을 그대로 적어 보세요", text: $utterance, axis: .vertical)
                        .lineLimit(3...6)
                }
                Section {
                    Picker("어떤 일인가요?", selection: $category) {
                        ForEach(ScenarioCategory.allCases) { Text($0.label).tag($0) }
                    }
                } footer: {
                    Text("적은 말은 내 기록에만 남고, 개발자에게 보내지 않습니다.")
                        .font(.body)
                }
            }
            .navigationTitle("내 상황")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("닫기") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("연습하기") {
                        guard let scenario else { return }
                        dismiss()
                        onStart(scenario)
                    }
                    .disabled(scenario == nil)
                }
            }
        }
    }
}
