//
//  AssessmentLogicTests.swift
//  Unit-Tests der Auswertungslogik mit Swift Testing.
//  Die Suite ist @MainActor, weil das ViewModel auf den Main Actor festgelegt ist.
//

import Foundation
import Testing
@testable import SelfAssessment

@MainActor
struct AssessmentLogicTests {

    /// Eigene UserDefaults-Instanz je Test, damit Tests reproduzierbar sind.
    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "SelfAssessmentTests-\(UUID().uuidString)")!
    }

    /// Beantwortet alle Fragen so, dass ausschließlich der angegebene Lerntyp Punkte erhält.
    private func answerAll(favoring type: LearningType, in viewModel: AssessmentViewModel) {
        for question in viewModel.questions {
            switch question.kind {
            case .single(let options):
                let best = options.max { ($0.weights[type] ?? 0) < ($1.weights[type] ?? 0) }!
                viewModel.selectSingle(best, in: question)
            case .multiple(let options):
                for option in options where (option.weights[type] ?? 0) > 0 {
                    viewModel.toggleMultiple(option, in: question)
                }
            case .scale(_, let scaleType):
                viewModel.answers[question.id] = .scale(scaleType == type ? 5 : 1)
            case .text:
                viewModel.answers[question.id] = .text("  Okan  ")
            }
        }
    }

    @Test("Eindeutige Antworten ergeben 100 % für den passenden Lerntyp")
    func dominantTypeIsDetected() {
        let viewModel = AssessmentViewModel(defaults: makeDefaults())
        answerAll(favoring: .visual, in: viewModel)
        viewModel.evaluate()

        let result = try! #require(viewModel.result)
        #expect(result.score(for: .visual) == 100)
        #expect(result.dominantTypes == [.visual])
        #expect(result.headline == "Visueller Lerntyp")
    }

    @Test("Der eingegebene Name wird ohne Leerzeichen übernommen")
    func nameIsTrimmed() {
        let viewModel = AssessmentViewModel(defaults: makeDefaults())
        answerAll(favoring: .auditory, in: viewModel)
        viewModel.evaluate()
        #expect(viewModel.result?.name == "Okan")
    }

    @Test("Ähnliche Werte innerhalb von 5 Prozentpunkten ergeben einen Mischtyp")
    func mixedTypeIsDetected() {
        let result = AssessmentResult(
            date: Date(),
            name: "",
            scores: ["visual": 80, "auditory": 77, "communicative": 30, "kinesthetic": 20]
        )
        #expect(Set(result.dominantTypes) == [.visual, .auditory])
        #expect(result.headline.hasPrefix("Mischtyp"))
    }

    @Test("Mehrfachauswahl: erneutes Antippen hebt die Auswahl auf")
    func multipleChoiceToggle() {
        let viewModel = AssessmentViewModel(defaults: makeDefaults())
        let question = viewModel.questions.first { if case .multiple = $0.kind { return true }; return false }!
        guard case .multiple(let options) = question.kind else { return }

        #expect(viewModel.isAnswered(question) == false)
        viewModel.toggleMultiple(options[0], in: question)
        #expect(viewModel.isAnswered(question))
        viewModel.toggleMultiple(options[0], in: question)
        #expect(viewModel.isAnswered(question) == false)
    }

    @Test("Das Ergebnis bleibt nach einem Neustart der App erhalten")
    func resultIsPersisted() {
        let defaults = makeDefaults()
        let first = AssessmentViewModel(defaults: defaults)
        answerAll(favoring: .kinesthetic, in: first)
        first.evaluate()

        let second = AssessmentViewModel(defaults: defaults)
        #expect(second.lastResult?.headline == first.result?.headline)
        #expect(second.lastResult?.scores == first.result?.scores)
    }
}
