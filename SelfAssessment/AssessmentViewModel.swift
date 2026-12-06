//
//  AssessmentViewModel.swift
//  Zentrale Logik: Navigation, Speichern der Antworten, Auswertung und Persistenz.
//

import SwiftUI
import Observation

/// @Observable (Observation-Framework, ab iOS 17): Views werden nur neu gezeichnet,
/// wenn sich eine Eigenschaft ändert, die sie tatsächlich lesen.
/// @MainActor: Alle Zustandsänderungen laufen auf dem Main Actor (Swift-6-Sprachmodus).
@MainActor
@Observable
final class AssessmentViewModel {

    // MARK: - Zustand

    /// Navigationspfad des NavigationStack (leer = Startscreen).
    var path: [Route] = []
    /// Antworten, Schlüssel = Question.id
    var answers: [Int: Answer] = [:]
    /// Ergebnis des aktuellen Durchlaufs.
    private(set) var result: AssessmentResult?
    /// Zuletzt gespeichertes Ergebnis (wird auf dem Startscreen angezeigt).
    private(set) var lastResult: AssessmentResult?

    let questions: [Question]

    static let scaleLabels = ["Trifft gar nicht zu", "Trifft eher nicht zu", "Teils, teils", "Trifft eher zu", "Trifft voll zu"]

    @ObservationIgnored private let storageKey = "lastAssessmentResult"
    @ObservationIgnored private let defaults: UserDefaults

    /// Fragen und UserDefaults sind austauschbar, damit die Logik testbar bleibt.
    init(questions: [Question] = QuestionCatalog.questions,
         defaults: UserDefaults = .standard) {
        self.questions = questions
        self.defaults = defaults
        self.lastResult = loadResult()
    }

    // MARK: - Navigation

    func start() {
        answers = [:]
        result = nil
        path = [.question(0)]
    }

    func next(after index: Int) {
        if index + 1 < questions.count {
            path.append(.question(index + 1))
        } else {
            evaluate()
            path.append(.result)
        }
    }

    func restart() {
        answers = [:]
        result = nil
        path = []
    }

    func isLast(_ index: Int) -> Bool {
        index == questions.count - 1
    }

    // MARK: - Benutzerinteraktion

    /// Setzt für Schieberegler-Fragen den Startwert 3 („Teils, teils“).
    func prepareDefault(for question: Question) {
        if case .scale = question.kind, answers[question.id] == nil {
            answers[question.id] = .scale(3)
        }
    }

    /// Prüft, ob die Frage ausreichend beantwortet wurde, um fortzufahren.
    func isAnswered(_ question: Question) -> Bool {
        switch question.kind {
        case .single:
            if case .single = answers[question.id] { return true }
            return false
        case .multiple:
            if case .multiple(let ids) = answers[question.id] { return !ids.isEmpty }
            return false
        case .scale, .text:
            return true
        }
    }

    func isSelected(_ option: AnswerOption, in question: Question) -> Bool {
        switch answers[question.id] {
        case .single(let id):
            return id == option.id
        case .multiple(let ids):
            return ids.contains(option.id)
        default:
            return false
        }
    }

    func selectSingle(_ option: AnswerOption, in question: Question) {
        answers[question.id] = .single(option.id)
    }

    func toggleMultiple(_ option: AnswerOption, in question: Question) {
        var ids: Set<String> = []
        if case .multiple(let existing) = answers[question.id] {
            ids = existing
        }
        if ids.contains(option.id) {
            ids.remove(option.id)
        } else {
            ids.insert(option.id)
        }
        answers[question.id] = .multiple(ids)
    }

    func scaleBinding(for question: Question) -> Binding<Double> {
        Binding(
            get: {
                if case .scale(let value) = self.answers[question.id] {
                    return Double(value)
                }
                return 3
            },
            set: { newValue in
                self.answers[question.id] = .scale(Int(newValue.rounded()))
            }
        )
    }

    func textBinding(for question: Question) -> Binding<String> {
        Binding(
            get: {
                if case .text(let value) = self.answers[question.id] {
                    return value
                }
                return ""
            },
            set: { newValue in
                self.answers[question.id] = .text(newValue)
            }
        )
    }

    // MARK: - Auswertung

    /// Berechnet für jeden Lerntyp den erreichten Anteil an der maximal
    /// möglichen Punktzahl (0–100 %). So bleiben die Werte vergleichbar,
    /// auch wenn ein Lerntyp in mehr Fragen vorkommt als ein anderer.
    func evaluate() {
        var points: [LearningType: Double] = [:]
        var maxPoints: [LearningType: Double] = [:]

        for question in questions {
            switch question.kind {
            case .single(let options):
                for type in LearningType.allCases {
                    let best = options.map { $0.weights[type] ?? 0 }.max() ?? 0
                    maxPoints[type, default: 0] += Double(best)
                }
                if case .single(let id) = answers[question.id],
                   let option = options.first(where: { $0.id == id }) {
                    add(option.weights, to: &points)
                }

            case .multiple(let options):
                for option in options {
                    add(option.weights, to: &maxPoints)
                }
                if case .multiple(let ids) = answers[question.id] {
                    for option in options where ids.contains(option.id) {
                        add(option.weights, to: &points)
                    }
                }

            case .scale(_, let type):
                // Skala 1–5 ergibt 0–4 Punkte
                maxPoints[type, default: 0] += 4
                if case .scale(let value) = answers[question.id] {
                    points[type, default: 0] += Double(value - 1)
                }

            case .text:
                break
            }
        }

        var scores: [String: Double] = [:]
        for type in LearningType.allCases {
            let maximum = maxPoints[type] ?? 0
            let reached = points[type] ?? 0
            scores[type.rawValue] = maximum > 0 ? (reached / maximum * 100).rounded() : 0
        }

        let newResult = AssessmentResult(date: Date(), name: enteredName, scores: scores)
        result = newResult
        lastResult = newResult
        saveResult(newResult)
    }

    private var enteredName: String {
        for question in questions {
            if case .text = question.kind, case .text(let value) = answers[question.id] {
                return value.trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        return ""
    }

    private func add(_ weights: [LearningType: Int], to dictionary: inout [LearningType: Double]) {
        for (type, value) in weights {
            dictionary[type, default: 0] += Double(value)
        }
    }

    // MARK: - Persistenz (UserDefaults)

    private func saveResult(_ result: AssessmentResult) {
        if let data = try? JSONEncoder().encode(result) {
            defaults.set(data, forKey: storageKey)
        }
    }

    private func loadResult() -> AssessmentResult? {
        guard let data = defaults.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(AssessmentResult.self, from: data)
    }

    /// Textzusammenfassung zum Teilen über das Share-Sheet.
    func shareText(for result: AssessmentResult) -> String {
        var lines = ["Mein Ergebnis im Lerntyp-Check: \(result.headline)"]
        for type in result.ranking {
            lines.append("\(type.shortTitle): \(Int(result.score(for: type))) %")
        }
        return lines.joined(separator: "\n")
    }
}
