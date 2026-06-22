import SwiftUI

enum FlowStep {
    case scan
    case product
    case profile
    case decision
    case result
    case summary
}

struct AppFlowView: View {
    @State private var step: FlowStep = .scan
    @State private var recognizedText = ""
    @State private var supplement: Supplement?
    @State private var profile: UserProfile?
    @State private var choice: IntakeChoice?
    @State private var result: SafetyResult?

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.03, green: 0.11, blue: 0.15), Color(red: 0.05, green: 0.24, blue: 0.19)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            switch step {
            case .scan:
                ScanScreen { matchedSupplement, text in
                    recognizedText = text
                    supplement = matchedSupplement
                    step = .product
                }
            case .product:
                if let supplement {
                    ProductInfoScreen(supplement: supplement, recognizedText: recognizedText) {
                        step = .profile
                    }
                }
            case .profile:
                ProfileScreen { selectedProfile in
                    profile = selectedProfile
                    step = .decision
                }
            case .decision:
                if let supplement, let profile {
                    DecisionScreen(supplement: supplement, profile: profile) { selectedChoice in
                        choice = selectedChoice
                        result = SafetyEngine.evaluate(supplement: supplement, profile: profile, choice: selectedChoice)
                        step = .result
                    }
                }
            case .result:
                if let supplement, let profile, let choice, let result {
                    ResultScreen(supplement: supplement, profile: profile, choice: choice, result: result) {
                        step = .summary
                    }
                }
            case .summary:
                if let supplement, let profile, let choice, let result {
                    SummaryScreen(supplement: supplement, profile: profile, choice: choice, result: result) {
                        reset()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func reset() {
        recognizedText = ""
        supplement = nil
        profile = nil
        choice = nil
        result = nil
        step = .scan
    }
}
