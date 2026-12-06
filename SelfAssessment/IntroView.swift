//
//  IntroView.swift
//  Einleitender Screen mit der Zielsetzung des Tests.
//

import SwiftUI

struct IntroView: View {
    @Environment(AssessmentViewModel.self) private var viewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 64))
                    .foregroundStyle(.tint)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                    .accessibilityHidden(true)

                Text("Welcher Lerntyp bist du?")
                    .font(.largeTitle.bold())

                Text("Dieser Test hilft dir herauszufinden, wie du am besten lernst. Beantworte \(viewModel.questions.count) kurze Fragen und erhalte eine Einschätzung deines Lerntyps sowie passende Tipps für dein Studium.")
                    .font(.body)

                VStack(alignment: .leading, spacing: 12) {
                    InfoRow(icon: "clock", text: "Dauer: ca. 3 Minuten")
                    InfoRow(icon: "list.bullet.rectangle", text: "Einfach- und Mehrfachauswahl, Schieberegler, Texteingabe")
                    InfoRow(icon: "lock.shield", text: "Deine Antworten bleiben auf deinem Gerät")
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))

                if let last = viewModel.lastResult {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Dein letztes Ergebnis")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(last.headline)
                            .font(.headline)
                        Text(last.date, style: .date)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 16).stroke(Color.accentColor, lineWidth: 1))
                }

                Button {
                    viewModel.start()
                } label: {
                    Text("Test starten")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
        }
        .navigationTitle("Lerntyp-Check")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct InfoRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .frame(width: 24)
                .foregroundStyle(.tint)
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    NavigationStack {
        IntroView()
    }
    .environment(AssessmentViewModel())
}
