import SwiftUI

struct RootView: View {
    @State private var selection = StagedScreen.tab

    var body: some View {
        TabView(selection: $selection) {
            PracticeView()
                .tabItem { Label("연습", systemImage: "mic.circle") }
                .tag(0)

            ScenarioListView()
                .tabItem { Label("사례", systemImage: "square.stack") }
                .tag(1)

            HistoryView()
                .tabItem { Label("기록", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(2)

            PrinciplesView()
                .tabItem { Label("원칙", systemImage: "book") }
                .tag(3)
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: Attempt.self, inMemory: true)
}
