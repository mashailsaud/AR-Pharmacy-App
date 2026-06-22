import SwiftUI

struct ScanScreen: View {
    let onSupplement: (Supplement, String) -> Void
    @State private var recognizedText = ""

    var body: some View {
        ZStack {
            CameraScannerView(recognizedText: $recognizedText, onSupplement: onSupplement)
                .ignoresSafeArea()

            VStack {
                HeaderView(step: 1, title: "Launch & Scan")
                    .padding(.top, 18)

                Spacer()

                ScanReticle()
                    .frame(width: 170, height: 170)

                Spacer()

                VStack(spacing: 10) {
                    Text("AR for Pharmacies")
                        .font(.title2.weight(.semibold))
                    Text("Scan the supplement label to check safety")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.82))
                    ScanStatusView(recognizedText: recognizedText)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 42)
            }
        }
    }
}

struct ScanStatusView: View {
    let recognizedText: String

    var body: some View {
        let cleaned = recognizedText.trimmingCharacters(in: .whitespacesAndNewlines)
        VStack(spacing: 6) {
            Text(cleaned.isEmpty ? "Reading label..." : "Detected: \(cleaned)")
                .font(.caption.weight(.medium))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)

            if !cleaned.isEmpty && SafetyEngine.matchSupplement(in: cleaned) == nil {
                Text("No supplement match in local DB")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.yellow)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(.black.opacity(0.46), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct ProductInfoScreen: View {
    let supplement: Supplement
    let recognizedText: String
    let onNext: () -> Void

    var body: some View {
        ScreenShell(step: 2, title: "Product Info") {
            VStack(spacing: 24) {
                Spacer()
                SupplementBottleView(name: supplement.name, strength: supplement.strength)

                InfoPanel(rows: [
                    ("Name", supplement.name),
                    ("Benefit", supplement.benefit),
                    ("Recommended Dose", supplement.recommendedDose),
                    ("Detected", recognizedText.isEmpty ? supplement.name : recognizedText)
                ])

                PrimaryButton(title: "Choose Profile", systemImage: "person.crop.circle", action: onNext)
            }
        }
    }
}

struct ProfileScreen: View {
    let onSelect: (UserProfile) -> Void

    var body: some View {
        ScreenShell(step: 3, title: "Choose Your Profile") {
            VStack(spacing: 16) {
                Text("Who are you?")
                    .font(.title2.weight(.semibold))
                    .padding(.top, 28)

                ForEach(UserProfile.allCases) { profile in
                    Button {
                        onSelect(profile)
                    } label: {
                        HStack(spacing: 16) {
                            Image(systemName: profile.icon)
                                .font(.title2)
                                .frame(width: 34)
                            Text(profile.rawValue)
                                .font(.headline)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.white.opacity(0.55))
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
        }
    }
}

struct DecisionScreen: View {
    let supplement: Supplement
    let profile: UserProfile
    let onSelect: (IntakeChoice) -> Void

    var body: some View {
        ScreenShell(step: 4, title: "Make a Decision") {
            VStack(spacing: 16) {
                Text("What would you like to do?")
                    .font(.title2.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .padding(.top, 28)

                Text("\(supplement.name) • \(profile.rawValue)")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.72))

                ChoiceButton(title: IntakeChoice.recommended.rawValue, color: .green, icon: "checkmark.circle.fill") {
                    onSelect(.recommended)
                }
                ChoiceButton(title: IntakeChoice.highDose.rawValue, color: .red, icon: "exclamationmark.triangle.fill") {
                    onSelect(.highDose)
                }
                ChoiceButton(title: IntakeChoice.unchecked.rawValue, color: .orange, icon: "questionmark.circle.fill") {
                    onSelect(.unchecked)
                }
                Spacer()
            }
        }
    }
}

struct ResultScreen: View {
    let supplement: Supplement
    let profile: UserProfile
    let choice: IntakeChoice
    let result: SafetyResult
    let onNext: () -> Void

    var body: some View {
        ScreenShell(step: result.isSafe ? 6 : 5, title: result.title) {
            VStack(spacing: 22) {
                Spacer()
                Image(systemName: result.isSafe ? "checkmark.circle" : "exclamationmark.triangle")
                    .font(.system(size: 86, weight: .light))
                    .foregroundStyle(result.isSafe ? .green : .red)

                Text(result.isSafe ? "SAFE USAGE!" : "WARNING!")
                    .font(.title.weight(.bold))

                Text(result.message)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.84))

                VStack(alignment: .leading, spacing: 10) {
                    Text("Tips")
                        .font(.headline)
                    ForEach(result.tips, id: \.self) { tip in
                        Label(tip, systemImage: "leaf.fill")
                            .font(.subheadline)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))

                PrimaryButton(title: "Final Score", systemImage: "chart.pie.fill", action: onNext)
            }
        }
        .background(result.isSafe ? Color.green.opacity(0.18) : Color.red.opacity(0.22))
    }
}

struct SummaryScreen: View {
    let supplement: Supplement
    let profile: UserProfile
    let choice: IntakeChoice
    let result: SafetyResult
    let onReset: () -> Void

    var body: some View {
        ScreenShell(step: 8, title: "Final Score & Summary") {
            VStack(spacing: 22) {
                Spacer()
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.14), lineWidth: 18)
                    Circle()
                        .trim(from: 0, to: CGFloat(result.score) / 100)
                        .stroke(result.isSafe ? .green : .orange, style: StrokeStyle(lineWidth: 18, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(result.score)%")
                        .font(.system(size: 52, weight: .bold))
                }
                .frame(width: 190, height: 190)

                Text(result.isSafe ? "Great Job!" : "Review Needed")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(result.isSafe ? .green : .orange)

                InfoPanel(rows: [
                    ("Product", "\(supplement.name) \(supplement.strength)"),
                    ("Profile", profile.rawValue),
                    ("Choice", choice.rawValue),
                    ("Safety", result.isSafe ? "Recommended" : "Needs caution")
                ])

                PrimaryButton(title: "Try Again", systemImage: "arrow.clockwise", action: onReset)
            }
        }
    }
}

struct ScreenShell<Content: View>: View {
    let step: Int
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            HeaderView(step: step, title: title)
                .padding(.top, 18)
                .padding(.horizontal, 20)

            content
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
        }
    }
}

struct HeaderView: View {
    let step: Int
    let title: String

    var body: some View {
        HStack(spacing: 10) {
            Text("\(step)")
                .font(.headline.weight(.bold))
                .frame(width: 34, height: 34)
                .background(Color.blue, in: Circle())
            Text(title)
                .font(.headline.weight(.semibold))
            Spacer()
            Image(systemName: "shield.lefthalf.filled")
                .foregroundStyle(.green)
        }
        .foregroundStyle(.white)
    }
}

struct ScanReticle: View {
    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.62), style: StrokeStyle(lineWidth: 2, dash: [8, 8]))
            ForEach(0..<4) { index in
                Rectangle()
                    .fill(.white)
                    .frame(width: 3, height: 32)
                    .offset(y: -82)
                    .rotationEffect(.degrees(Double(index) * 90))
            }
        }
        .shadow(color: .black.opacity(0.5), radius: 20)
    }
}

struct SupplementBottleView: View {
    let name: String
    let strength: String

    var body: some View {
        VStack(spacing: 10) {
            Capsule()
                .fill(.white.opacity(0.9))
                .frame(width: 74, height: 22)
            RoundedRectangle(cornerRadius: 18)
                .fill(LinearGradient(colors: [.white, .gray.opacity(0.65)], startPoint: .top, endPoint: .bottom))
                .frame(width: 116, height: 170)
                .overlay {
                    VStack {
                        Text(name)
                            .font(.headline)
                            .foregroundStyle(.black)
                            .multilineTextAlignment(.center)
                        Text(strength)
                            .font(.subheadline)
                            .foregroundStyle(.black.opacity(0.74))
                    }
                    .padding(10)
                }
                .shadow(color: .cyan.opacity(0.6), radius: 22)
        }
    }
}

struct InfoPanel: View {
    let rows: [(String, String)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(rows, id: \.0) { label, value in
                HStack(alignment: .top) {
                    Text(label + ":")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.72))
                        .frame(width: 132, alignment: .leading)
                    Text(value)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                    Spacer(minLength: 0)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct PrimaryButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green, in: RoundedRectangle(cornerRadius: 8))
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }
}

struct ChoiceButton: View {
    let title: String
    let color: Color
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(color, in: RoundedRectangle(cornerRadius: 8))
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }
}
