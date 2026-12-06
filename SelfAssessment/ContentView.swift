//
//  ContentView.swift
//  Wurzel-View mit NavigationStack. Steuert über den Pfad im ViewModel,
//  welcher Screen angezeigt wird: Start -> Frage 1 ... Frage n -> Ergebnis.
//

import SwiftUI

struct ContentView: View {
    /// Einzige Instanz des ViewModels; wird über das Environment weitergereicht.
    @State private var viewModel = AssessmentViewModel()

    var body: some View {
        NavigationStack(path: $viewModel.path) {
            IntroView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .question(let index):
                        QuestionView(index: index)
                    case .result:
                        ResultView()
                    }
                }
        }
        .environment(viewModel)
    }
}

#Preview {
    ContentView()
}
