import AppIntents

/// "마음이 힘든 친구에게 뭐라고 하지?"에 앱을 열지 않고 답한다.
struct ComfortWordsIntent: AppIntent {
    static let title: LocalizedStringResource = "Find Comforting Words"
    static let description = IntentDescription("Suggests something you could say to someone who is having a hard time.")

    @Parameter(title: "Situation", requestValueDialog: IntentDialog("What are they going through?"))
    var situation: ComfortSituation

    static var parameterSummary: some ParameterSummary {
        Summary("Find comforting words for \(\.$situation)")
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let answers = ScenarioLibrary.all.filter { $0.category == situation.category }.flatMap(\.modelAnswers)
        let words = answers.randomElement() ?? ScenarioLibrary.all[0].modelAnswers[0]
        return .result(value: words, dialog: "\(words)")
    }
}

enum ComfortSituation: String, AppEnum {
    case loss, failure, relationship, health, work, family, selfBlame, vague

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Situation"
    static let caseDisplayRepresentations: [ComfortSituation: DisplayRepresentation] = [
        .loss: "Loss",
        .failure: "Setbacks",
        .relationship: "Relationships",
        .health: "Health",
        .work: "Work",
        .family: "Family",
        .selfBlame: "Self-blame",
        .vague: "Hard to explain",
    ]

    var category: ScenarioCategory {
        switch self {
        case .loss: return .loss
        case .failure: return .failure
        case .relationship: return .relationship
        case .health: return .health
        case .work: return .work
        case .family: return .family
        case .selfBlame: return .selfBlame
        case .vague: return .vague
        }
    }
}

struct ComfortShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ComfortWordsIntent(),
            phrases: [
                "Find comforting words in \(.applicationName)",
                "Find words about \(\.$situation) in \(.applicationName)",
            ],
            shortTitle: "Comforting Words",
            systemImageName: "text.bubble"
        )
    }
}
