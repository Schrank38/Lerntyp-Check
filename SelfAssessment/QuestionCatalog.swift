//
//  QuestionCatalog.swift
//  Fragenkatalog des Self-Assessments. Neue Fragen können hier ergänzt werden,
//  ohne dass Views oder Auswertungslogik angepasst werden müssen.
//

import Foundation

enum QuestionCatalog {
    static let questions: [Question] = [
        Question(
            id: 0,
            title: "Wie dürfen wir dich nennen?",
            hint: "Dein Name wird nur für die persönliche Ergebnisanzeige verwendet.",
            kind: .text(placeholder: "Vorname (optional)")
        ),
        Question(
            id: 1,
            title: "Du möchtest eine neue Software kennenlernen. Was tust du zuerst?",
            hint: "Wähle eine Antwort.",
            kind: .single([
                AnswerOption(text: "Ich schaue mir Screenshots oder Erklärgrafiken an.", weights: [.visual: 2]),
                AnswerOption(text: "Ich höre mir eine Erklärung oder einen Podcast an.", weights: [.auditory: 2]),
                AnswerOption(text: "Ich frage jemanden, der sich damit auskennt.", weights: [.communicative: 2]),
                AnswerOption(text: "Ich probiere einfach alles selbst aus.", weights: [.kinesthetic: 2])
            ])
        ),
        Question(
            id: 2,
            title: "Wie sehr stimmst du zu?",
            hint: "Bewege den Schieberegler.",
            kind: .scale(statement: "Mindmaps, Skizzen und farbige Markierungen helfen mir beim Lernen.", type: .visual)
        ),
        Question(
            id: 3,
            title: "Wie bereitest du dich am liebsten auf eine Prüfung vor?",
            hint: "Wähle eine Antwort.",
            kind: .single([
                AnswerOption(text: "Mit Zusammenfassungen, Diagrammen und Karteikarten.", weights: [.visual: 2]),
                AnswerOption(text: "Ich lese mir den Stoff laut vor oder höre Aufnahmen.", weights: [.auditory: 2]),
                AnswerOption(text: "In einer Lerngruppe, in der wir uns gegenseitig abfragen.", weights: [.communicative: 2]),
                AnswerOption(text: "Mit Übungsaufgaben und praktischen Beispielen.", weights: [.kinesthetic: 2])
            ])
        ),
        Question(
            id: 4,
            title: "Welche Lernmaterialien nutzt du gerne?",
            hint: "Mehrfachauswahl möglich.",
            kind: .multiple([
                AnswerOption(text: "Infografiken und Schaubilder", weights: [.visual: 1]),
                AnswerOption(text: "Lehrvideos", weights: [.visual: 1, .auditory: 1]),
                AnswerOption(text: "Podcasts und Hörbücher", weights: [.auditory: 1]),
                AnswerOption(text: "Diskussionsforen", weights: [.communicative: 1]),
                AnswerOption(text: "Lerngruppen", weights: [.communicative: 1]),
                AnswerOption(text: "Lernspiele und Simulationen", weights: [.kinesthetic: 1]),
                AnswerOption(text: "Praxisprojekte und Laborübungen", weights: [.kinesthetic: 1])
            ])
        ),
        Question(
            id: 5,
            title: "Wie sehr stimmst du zu?",
            hint: "Bewege den Schieberegler.",
            kind: .scale(statement: "Ich kann mir Inhalte gut merken, wenn ich sie einmal gehört habe.", type: .auditory)
        ),
        Question(
            id: 6,
            title: "Du sollst jemandem einen Weg erklären. Wie gehst du vor?",
            hint: "Wähle eine Antwort.",
            kind: .single([
                AnswerOption(text: "Ich zeichne eine kleine Karte.", weights: [.visual: 2]),
                AnswerOption(text: "Ich beschreibe den Weg ausführlich mit Worten.", weights: [.auditory: 2]),
                AnswerOption(text: "Wir gehen ein Stück gemeinsam und sprechen darüber.", weights: [.communicative: 1, .kinesthetic: 1]),
                AnswerOption(text: "Ich zeige die Richtung mit Gesten.", weights: [.kinesthetic: 2])
            ])
        ),
        Question(
            id: 7,
            title: "Wie sehr stimmst du zu?",
            hint: "Bewege den Schieberegler.",
            kind: .scale(statement: "Wenn ich einen Sachverhalt jemandem erkläre, verstehe ich ihn selbst besser.", type: .communicative)
        ),
        Question(
            id: 8,
            title: "In welchen Situationen lernst du besonders gut?",
            hint: "Mehrfachauswahl möglich.",
            kind: .multiple([
                AnswerOption(text: "Wenn ich Notizen mit Farben und Symbolen mache", weights: [.visual: 1]),
                AnswerOption(text: "Wenn ich Inhalte vor mich hin spreche", weights: [.auditory: 1]),
                AnswerOption(text: "Wenn ich mit anderen über das Thema diskutiere", weights: [.communicative: 1]),
                AnswerOption(text: "Wenn ich jederzeit Fragen stellen kann", weights: [.communicative: 1]),
                AnswerOption(text: "Wenn ich mich dabei bewege oder etwas in der Hand habe", weights: [.kinesthetic: 1])
            ])
        ),
        Question(
            id: 9,
            title: "Wie sehr stimmst du zu?",
            hint: "Bewege den Schieberegler.",
            kind: .scale(statement: "Ich lerne am besten, wenn ich etwas selbst ausprobiere oder baue.", type: .kinesthetic)
        )
    ]
}
