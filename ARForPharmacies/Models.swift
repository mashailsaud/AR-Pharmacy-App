import Foundation
import SwiftUI

enum UserProfile: String, CaseIterable, Identifiable {
    case adult = "Adult"
    case child = "Child"
    case pregnant = "Pregnant"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .adult: "person.fill"
        case .child: "figure.and.child.holdinghands"
        case .pregnant: "figure"
        }
    }
}

enum IntakeChoice: String, Identifiable {
    case recommended = "Take Recommended Dose"
    case highDose = "Take High Dose"
    case unchecked = "Take Without Checking"

    var id: String { rawValue }
}

struct Supplement: Identifiable, Hashable {
    let id: String
    let name: String
    let strength: String
    let benefit: String
    let recommendedDose: String
    let highDoseRisk: String
    let profileWarnings: [UserProfile: String]
}

struct SafetyResult {
    let isSafe: Bool
    let title: String
    let message: String
    let tips: [String]
    let score: Int
}

enum SafetyEngine {
    static let supplements: [Supplement] = [
        Supplement(
            id: "vitamin-c",
            name: "Vitamin C",
            strength: "500 mg",
            benefit: "Immune support",
            recommendedDose: "500 mg/day",
            highDoseRisk: "High doses may cause stomach upset and kidney stone risk.",
            profileWarnings: [.child: "Use pediatric dosing only.", .pregnant: "Confirm dose with your clinician."]
        ),
        Supplement(
            id: "vitamin-a",
            name: "Vitamin A",
            strength: "900 mcg",
            benefit: "Vision and immune support",
            recommendedDose: "700-900 mcg/day",
            highDoseRisk: "High doses may cause liver toxicity and can be dangerous in pregnancy.",
            profileWarnings: [.child: "Use pediatric dosing only.", .pregnant: "Avoid high doses unless prescribed."]
        ),
        Supplement(
            id: "vitamin-b12",
            name: "Vitamin B12",
            strength: "500 mcg",
            benefit: "Energy metabolism and nerve support",
            recommendedDose: "2.4 mcg/day",
            highDoseRisk: "High doses are usually tolerated, but may be unnecessary without deficiency.",
            profileWarnings: [.child: "Use pediatric dosing only.", .pregnant: "Confirm dose if taking prenatal vitamins."]
        ),
        Supplement(
            id: "vitamin-d",
            name: "Vitamin D3",
            strength: "1000 IU",
            benefit: "Bone and immune support",
            recommendedDose: "1000 IU/day",
            highDoseRisk: "High doses may raise calcium levels and cause nausea or weakness.",
            profileWarnings: [.child: "Use age-appropriate pediatric dosing.", .pregnant: "Avoid high doses unless prescribed."]
        ),
        Supplement(
            id: "vitamin-e",
            name: "Vitamin E",
            strength: "15 mg",
            benefit: "Antioxidant support",
            recommendedDose: "15 mg/day",
            highDoseRisk: "High doses may increase bleeding risk, especially with blood thinners.",
            profileWarnings: [.child: "Use pediatric dosing only.", .pregnant: "Avoid high doses unless prescribed."]
        ),
        Supplement(
            id: "vitamin-k",
            name: "Vitamin K",
            strength: "120 mcg",
            benefit: "Blood clotting and bone support",
            recommendedDose: "90-120 mcg/day",
            highDoseRisk: "High doses may interfere with blood thinner treatment plans.",
            profileWarnings: [.child: "Use pediatric dosing only.", .pregnant: "Confirm dose with your clinician."]
        ),
        Supplement(
            id: "zinc",
            name: "Zinc",
            strength: "15 mg",
            benefit: "Immune and skin support",
            recommendedDose: "8-11 mg/day",
            highDoseRisk: "High doses may cause nausea, stomach pain, and copper deficiency.",
            profileWarnings: [.child: "Use age-appropriate pediatric dosing only.", .pregnant: "Do not exceed pregnancy guidance unless prescribed."]
        ),
        Supplement(
            id: "magnesium",
            name: "Magnesium",
            strength: "200 mg",
            benefit: "Muscle and nerve support",
            recommendedDose: "200-400 mg/day",
            highDoseRisk: "High doses may cause diarrhea, low blood pressure, or medication interactions.",
            profileWarnings: [.child: "Use pediatric dosing only.", .pregnant: "Confirm dose with your clinician."]
        ),
        Supplement(
            id: "iron",
            name: "Iron",
            strength: "18 mg",
            benefit: "Red blood cell support",
            recommendedDose: "8-18 mg/day",
            highDoseRisk: "High doses may be toxic and can cause severe stomach symptoms.",
            profileWarnings: [.child: "Iron overdose is dangerous for children; use only if prescribed.", .pregnant: "Often used in pregnancy, but dose should be confirmed."]
        ),
        Supplement(
            id: "omega-3",
            name: "Omega-3",
            strength: "1000 mg",
            benefit: "Heart support",
            recommendedDose: "250-1000 mg/day",
            highDoseRisk: "High doses may increase bleeding risk, especially with blood thinners.",
            profileWarnings: [.child: "Use child-specific products.", .pregnant: "Choose purified products and confirm suitability."]
        ),
        Supplement(
            id: "calcium",
            name: "Calcium",
            strength: "500 mg",
            benefit: "Bone support",
            recommendedDose: "1000-1200 mg/day",
            highDoseRisk: "High doses may cause constipation and may increase kidney stone risk.",
            profileWarnings: [.child: "Use age-appropriate pediatric guidance.", .pregnant: "Confirm total intake from diet and prenatal supplements."]
        ),
        Supplement(
            id: "folic-acid",
            name: "Folic Acid",
            strength: "400 mcg",
            benefit: "Cell growth and pregnancy support",
            recommendedDose: "400 mcg/day",
            highDoseRisk: "High doses may mask vitamin B12 deficiency.",
            profileWarnings: [.child: "Use pediatric dosing only.", .pregnant: "Commonly recommended in pregnancy; confirm total prenatal intake."]
        )
    ]

    static func matchSupplement(in recognizedText: String) -> Supplement? {
        let text = recognizedText.lowercased()
        let aliases: [String: [String]] = [
            "vitamin-a": ["vitamin a", "vit a", "retinol"],
            "vitamin-b12": ["vitamin b12", "b12", "cobalamin"],
            "vitamin-c": ["vitamin c", "vit c", "ascorbic acid"],
            "vitamin-d": ["vitamin d", "vitamin d3", "d3", "cholecalciferol"],
            "vitamin-e": ["vitamin e", "vit e", "tocopherol"],
            "vitamin-k": ["vitamin k", "vit k", "phytonadione"],
            "zinc": ["zinc", "zinc gluconate", "zinc citrate", "zinc picolinate"],
            "magnesium": ["magnesium", "magnesium citrate", "magnesium glycinate", "magnesium oxide"],
            "iron": ["iron", "ferrous sulfate", "ferrous gluconate", "ferrous fumarate"],
            "omega-3": ["omega 3", "omega-3", "fish oil", "epa", "dha"],
            "calcium": ["calcium", "calcium carbonate", "calcium citrate"],
            "folic-acid": ["folic acid", "folate", "vitamin b9", "b9"]
        ]

        for supplement in supplements {
            let terms = aliases[supplement.id] ?? [supplement.name.lowercased()]
            if terms.contains(where: { text.contains($0) }) {
                return supplement
            }
        }

        return nil
    }

    static func evaluate(supplement: Supplement, profile: UserProfile, choice: IntakeChoice) -> SafetyResult {
        switch choice {
        case .recommended:
            return SafetyResult(
                isSafe: true,
                title: "Recommended Dose",
                message: "Safe usage. Follow the recommended dosage.",
                tips: profile == .adult
                    ? ["Stay consistent", "Do not exceed the label dose"]
                    : ["Use profile-specific guidance", supplement.profileWarnings[profile] ?? "Confirm with a clinician"],
                score: 80
            )
        case .highDose:
            return SafetyResult(
                isSafe: false,
                title: "High Dose",
                message: supplement.highDoseRisk,
                tips: ["Stick to the recommended dosage", "Ask a pharmacist before increasing intake"],
                score: 35
            )
        case .unchecked:
            return SafetyResult(
                isSafe: false,
                title: "Not Checked",
                message: "Taking supplements without checking dose and profile safety is not recommended.",
                tips: ["Review the product first", "Choose a profile before intake"],
                score: 50
            )
        }
    }
}
