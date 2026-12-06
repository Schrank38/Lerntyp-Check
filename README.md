# Lerntyp-Check

Self-Assessment-App für iOS, entwickelt mit SwiftUI und Swift 6. Die App ermittelt anhand von zehn Fragen den bevorzugten Lerntyp (visuell, auditiv, kommunikativ, motorisch) und gibt Lerntipps. Das Projekt entstand als Projektbericht im Kurs *Apple Mobile Solution Development II (DLAMSD02)* im Studiengang Wirtschaftsinformatik (B.Sc.) an der IU Internationale Hochschule. Dieses Repository enthält den vollständigen Quellcode zum Bericht „Lerntyp-Check – Konzeption und Entwicklung einer Self-Assessment-App für iOS mit SwiftUI und Swift 6“.

> Das Ergebnis ist eine Reflexionshilfe und keine Diagnose. Das zugrunde liegende Lerntypenmodell ist wissenschaftlich umstritten (Pashler et al., 2008).

## Funktionen

- Zehn Fragen mit vier Fragetypen: Texteingabe (Name), Einfachauswahl, Mehrfachauswahl und Schieberegler (Skala 1 bis 5)
- Fortschrittsbalken und Fragezähler, Zurück-Navigation mit erhaltenen Antworten
- Normalisierte Auswertung: Jeder Lerntyp kann dieselbe Maximalpunktzahl erreichen
- Erkennung von Mischtypen, wenn die Werte höchstens 5 Prozentpunkte auseinanderliegen
- Ergebnisanzeige mit Prozentverteilung, Lerntipps und Hinweis, dass es sich nicht um eine Diagnose handelt
- Speicherung des letzten Ergebnisses auf dem Gerät und Anzeige auf dem Startscreen
- Teilen einer Textzusammenfassung (ohne Namen) über das iOS-Share-Sheet
- Accessibility-Modifikatoren für VoiceOver (eine systematische Prüfung steht aus)

## Voraussetzungen

| Komponente | Version |
|---|---|
| Xcode | 16.3 |
| Swift | 6 (Strict Concurrency) |
| Mindestversion iOS | 17.0 |
| Geräte | iPhone und iPad |
| Abhängigkeiten | keine (nur Apple-Frameworks) |

## Projekt starten

1. Repository klonen oder als ZIP herunterladen.
2. `SelfAssessment.xcodeproj` in Xcode öffnen.
3. Einen Simulator oder ein Gerät wählen (z. B. iPhone 16).
4. Die App mit `Cmd+R` starten.

## Tests

Die Unit-Tests laufen mit `Cmd+U` in Xcode. Sie sind mit Swift Testing geschrieben und umfassen fünf Tests:

- Eindeutige Antworten ergeben 100 % für den passenden Lerntyp
- Der eingegebene Name wird ohne Leerzeichen übernommen
- Ähnliche Werte innerhalb von 5 Prozentpunkten ergeben einen Mischtyp
- Mehrfachauswahl: erneutes Antippen hebt die Auswahl auf
- Das Ergebnis bleibt nach einem Neustart der App erhalten

Automatisierte UI-Tests enthält das Projekt nicht.

## Projektstruktur

```
SelfAssessment.xcodeproj
SelfAssessment/
├── SelfAssessmentApp.swift       App-Einstieg, erzeugt das ViewModel
├── ContentView.swift             NavigationStack mit Pfad im ViewModel
├── IntroView.swift               Startscreen mit letztem Ergebnis
├── QuestionView.swift            Fragescreen für alle Fragetypen
├── ResultView.swift              Ergebnis, Lerntipps, Teilen
├── Models.swift                  LearningType, Question, Answer, AssessmentResult u. a.
├── QuestionCatalog.swift         Fragenkatalog mit Punktevergabe
└── AssessmentViewModel.swift     Zustand, Auswertung, Speicherung (@MainActor, @Observable)
SelfAssessmentTests/
└── AssessmentLogicTests.swift    Unit-Tests der Auswertungslogik
```

Architektur: MVVM. Das ViewModel hält den gesamten Zustand (Antworten, Navigationspfad, Ergebnis), die Views lesen ihn und lösen Methoden aus. Das Ergebnis wird als JSON in `UserDefaults` gespeichert.

## Datenschutz

Alle Eingaben und Ergebnisse bleiben auf dem Gerät. Es gibt keine Netzwerkzugriffe und keine Drittanbieter-Bibliotheken. Geteilt wird nur auf Auslösung der Nutzenden.

## Autor

Ahmet Okan Cetinkaya, IU Internationale Hochschule, Wirtschaftsinformatik (B.Sc.)
