//
//  ResultView.swift
//  Anzeige des Testergebnisses mit Lerntyp, Prozentbalken und Tipps.
//

import SwiftUI

struct ResultView: View {
    @Environment(AssessmentViewModel.self) private var viewModel

    var body: some View {
        Group {
            if let result = viewModel.result {
                content(for: result)
            } else {
                ProgressView("Auswertung läuft …")
            }
        }
        .navigationTitle("Ergebnis")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
    }

    private func content(for result: AssessmentResult) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(result.name.isEmpty ? "Dein Ergebnis" : "\(result.name), dein Ergebnis")
                    .font(.title2.bold())

                // Dominante(r) Lerntyp(en)
                ForEach(result.dominantTypes) { type in
                    VStack(alignment: .leading, spacing: 8) {
                        Label(type.title, systemImage: type.icon)
                            .font(.title3.bold())
                            .foregroundColor(type.color)
                        Text(type.typeDescription)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 16).fill(type.color.opacity(0.12)))
                }

                if result.dominantTypes.count > 1 {
                    Text("Du nutzt mehrere Lernkanäle ähnlich stark – kombiniere die Strategien!")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Verteilung aller Lerntypen
                VStack(alignment: .leading, spacing: 12) {
                    Text("Deine Verteilung")
                        .font(.headline)
                    ForEach(result.ranking) { type in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Label(type.shortTitle, systemImage: type.icon)
                                Spacer()
                                Text("\(Int(result.score(for: type))) %")
                                    .monospacedDigit()
                            }
                            .font(.subheadline)
                            ProgressView(value: result.score(for: type), total: 100)
                                .tint(type.color)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }

                // Tipps für den dominanten Lerntyp
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tipps für dich")
                        .font(.headline)
                    ForEach(result.dominantTypes.flatMap { $0.tips }, id: \.self) { tip in
                        Label(tip, systemImage: "lightbulb")
                            .font(.subheadline)
                    }
                }

                ShareLink(item: viewModel.shareText(for: result)) {
                    Label("Ergebnis teilen", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                Button {
                    viewModel.restart()
                } label: {
                    Text("Test wiederholen")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Text("Hinweis: Das Ergebnis ist eine spielerische Selbsteinschätzung und keine wissenschaftliche Diagnose.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
    }
}
