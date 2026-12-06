//
//  Models.swift
//  Datenmodell: Lerntypen, Fragen, Antwortoptionen, Antworten und Ergebnis.
//

import SwiftUI

/// Die vier Kategorien, in die eine teilnehmende Person eingeordnet wird.
enum LearningType: String, CaseIterable, Identifiable, Codable, Sendable {
    case visual
    case auditory
    case communicative
    case kinesthetic

    var id: String { rawValue }

    var title: String {
        switch self {
        case .visual: return "Visueller Lerntyp"
        case .auditory: return "Auditiver Lerntyp"
        case .communicative: return "Kommunikativer Lerntyp"
        case .kinesthetic: return "Motorischer Lerntyp"
        }
    }

    var shortTitle: String {
        switch self {
        case .visual: return "Visuell"
        case .auditory: return "Auditiv"
        case .communicative: return "Kommunikativ"
        case .kinesthetic: return "Motorisch"
        }
    }

    /// SF-Symbol, das den Lerntyp grafisch darstellt.
    var icon: String {
        switch self {
        case .visual: return "eye.fill"
        case .auditory: return "ear.fill"
        case .communicative: return "bubble.left.and.bubble.right.fill"
        case .kinesthetic: return "hand.raised.fill"
        }
    }

    var color: Color {
        switch self {
        case .visual: return .blue
        case .auditory: return .orange
        case .communicative: return .green
        case .kinesthetic: return .purple
        }
    }

    var typeDescription: String {
        switch self {
        case .visual:
            return "Du lernst am besten mit den Augen. Bilder, Grafiken, Farben und eine klare Struktur helfen dir, Inhalte zu verstehen und dir zu merken."
        case .auditory:
            return "Du lernst am besten über das Hören. Vorträge, Podcasts und das laute Wiederholen von Inhalten bleiben bei dir besonders gut hängen."
        case .communicative:
            return "Du lernst am besten im Austausch mit anderen. Diskussionen, Fragen und das Erklären von Inhalten vertiefen dein Verständnis."
        case .kinesthetic:
            return "Du lernst am besten durch Tun. Ausprobieren, Übungsaufgaben und praktische Beispiele machen Wissen für dich greifbar."
        }
    }

    var tips: [String] {
        switch self {
        case .visual:
            return ["Erstelle Mindmaps und Skizzen.",
                    "Arbeite mit Farbcodes und Textmarkern.",
                    "Nutze Erklärvideos mit Grafiken."]
        case .auditory:
            return ["Lies wichtige Inhalte laut vor.",
                    "Nimm Zusammenfassungen als Audio auf.",
                    "Höre Podcasts oder Vorlesungsaufzeichnungen."]
        case .communicative:
            return ["Gründe eine Lerngruppe.",
                    "Erkläre den Stoff einer anderen Person.",
                    "Nutze Foren und Sprechstunden für Fragen."]
        case .kinesthetic:
            return ["Löse viele Übungsaufgaben.",
                    "Setze Inhalte in kleinen Projekten um.",
                    "Lege beim Lernen kurze Bewegungspausen ein."]
        }
    }
}

/// Eine auswählbare Antwort. Die Gewichte legen fest, wie viele Punkte
/// die Antwort welchem Lerntyp gutschreibt.
struct AnswerOption: Identifiable, Hashable, Sendable {
    let text: String
    let weights: [LearningType: Int]

    var id: String { text }
}

/// Unterstützte Fragetypen.
enum QuestionKind: Sendable {
    /// Einfachauswahl – genau eine Option.
    case single([AnswerOption])
    /// Mehrfachauswahl – mindestens eine Option.
    case multiple([AnswerOption])
    /// Zustimmungsskala 1–5 (Schieberegler) zu einer Aussage.
    case scale(statement: String, type: LearningType)
    /// Freitext (wird nicht bewertet, sondern zur Personalisierung genutzt).
    case text(placeholder: String)
}

struct Question: Identifiable, Sendable {
    let id: Int
    let title: String
    let hint: String
    let kind: QuestionKind
}

/// Die gespeicherte Antwort zu einer Frage.
enum Answer: Equatable, Sendable {
    case single(String)
    case multiple(Set<String>)
    case scale(Int)
    case text(String)
}

/// Navigationsziele innerhalb des NavigationStack.
enum Route: Hashable, Sendable {
    case question(Int)
    case result
}

/// Ergebnis eines Durchlaufs. Codable, damit es dauerhaft gespeichert werden kann.
struct AssessmentResult: Codable, Equatable, Sendable {
    let date: Date
    let name: String
    /// Prozentwerte (0–100) je Lerntyp, Schlüssel = LearningType.rawValue
    let scores: [String: Double]

    func score(for type: LearningType) -> Double {
        scores[type.rawValue] ?? 0
    }

    /// Lerntypen absteigend nach Prozentwert sortiert.
    var ranking: [LearningType] {
        LearningType.allCases.sorted { score(for: $0) > score(for: $1) }
    }

    /// Dominante Lerntypen: der höchste Wert sowie alle Werte, die maximal
    /// 5 Prozentpunkte darunter liegen (dann handelt es sich um einen Mischtyp).
    var dominantTypes: [LearningType] {
        guard let top = ranking.first else { return [] }
        let topScore = score(for: top)
        return ranking.filter { topScore - score(for: $0) <= 5 }
    }

    var headline: String {
        let types = dominantTypes
        if types.count == 1, let type = types.first {
            return type.title
        }
        return "Mischtyp: " + types.map { $0.shortTitle }.joined(separator: " & ")
    }
}
