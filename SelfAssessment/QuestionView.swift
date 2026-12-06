//
//  QuestionView.swift
//  Ein Screen pro Frage. Je nach Fragetyp wird ein anderes Eingabeelement angezeigt.
//

import SwiftUI

struct QuestionView: View {
    @Environment(AssessmentViewModel.self) private var viewModel
    let index: Int

    private var question: Question { viewModel.questions[index] }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ProgressView(value: Double(index + 1), total: Double(viewModel.questions.count))
                .accessibilityLabel("Fortschritt")

            Text("Frage \(index + 1) von \(viewModel.questions.count)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(question.title)
                .font(.title2.bold())
                .fixedSize(horizontal: false, vertical: true)

            if !question.hint.isEmpty {
                Text(question.hint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            ScrollView {
                VStack(spacing: 12) {
                    answerArea
                }
                .padding(.vertical, 4)
            }

            Button {
                viewModel.next(after: index)
            } label: {
                Text(viewModel.isLast(index) ? "Auswerten" : "Weiter")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!viewModel.isAnswered(question))
        }
        .padding()
        .navigationTitle("Self-Assessment")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.prepareDefault(for: question)
        }
    }

    @ViewBuilder
    private var answerArea: some View {
        switch question.kind {
        case .single(let options):
            ForEach(options) { option in
                OptionRow(text: option.text,
                          isSelected: viewModel.isSelected(option, in: question),
                          isMultiple: false) {
                    viewModel.selectSingle(option, in: question)
                }
            }

        case .multiple(let options):
            ForEach(options) { option in
                OptionRow(text: option.text,
                          isSelected: viewModel.isSelected(option, in: question),
                          isMultiple: true) {
                    viewModel.toggleMultiple(option, in: question)
                }
            }

        case .scale(let statement, _):
            ScaleInput(statement: statement, value: viewModel.scaleBinding(for: question))

        case .text(let placeholder):
            TextField(placeholder, text: viewModel.textBinding(for: question))
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.words)
                .submitLabel(.next)
                .onSubmit {
                    viewModel.next(after: index)
                }
        }
    }
}

/// Auswählbare Antwortzeile (Kreis = Einfachauswahl, Quadrat = Mehrfachauswahl).
struct OptionRow: View {
    let text: String
    let isSelected: Bool
    let isMultiple: Bool
    let action: () -> Void

    private var iconName: String {
        if isMultiple {
            return isSelected ? "checkmark.square.fill" : "square"
        }
        return isSelected ? "checkmark.circle.fill" : "circle"
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .font(.title3)
                    .foregroundColor(isSelected ? .accentColor : .secondary)
                Text(text)
                    .multilineTextAlignment(.leading)
                    .foregroundColor(.primary)
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.accentColor.opacity(0.12) : Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Zustimmungsskala mit Schieberegler (1–5).
struct ScaleInput: View {
    let statement: String
    @Binding var value: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("„\(statement)“")
                .font(.title3)
                .italic()
                .fixedSize(horizontal: false, vertical: true)

            Slider(value: $value, in: 1...5, step: 1)
                .accessibilityValue(AssessmentViewModel.scaleLabels[Int(value) - 1])

            HStack {
                Text("gar nicht")
                Spacer()
                Text("voll")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Text(AssessmentViewModel.scaleLabels[Int(value) - 1])
                .font(.headline)
                .frame(maxWidth: .infinity)
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
    }
}
