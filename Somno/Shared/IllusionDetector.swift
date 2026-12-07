import Foundation

enum DetectorState: String, Codable {
    case okay
    case illusion
    case awareFatigue
    case overestimatedFatigue
}

struct DetectorSnapshot {
    let hoursAwake: Double
    let homeostaticPressure: Double
    let circadianPart: Double
    let personalCorrection: Double
    let performanceDrop: Double
    let feeling: Double
    let illusionIndex: Double
    let state: DetectorState
}

// V(t) = S(t) + C(t) + correction, P(t) = (KSS - mean) / sd, I(t) = V(t) - P(t)
enum IllusionDetector {
    static let performanceThreshold = 1.0
    static let illusionThreshold = 1.0
    static let lapseThresholdMs = 355.0

    static func homeostaticPressure(hoursAwake: Double, sleepDebtHours: Double) -> Double {
        0.05 * (hoursAwake - 8) + 0.06 * sleepDebtHours
    }

    static func circadianPart(hourOfDay: Double) -> Double {
        0.7 * cos(2 * Double.pi * (hourOfDay - 4.5) / 24)
    }

    static func feeling(kss: Int, baseline: PersonalBaseline) -> Double {
        (Double(kss) - baseline.kssMean) / baseline.kssSd
    }

    static func measuredPerformanceDrop(medianReactionMs: Double, lapses: Int, baseline: PersonalBaseline) -> Double {
        let reactionDrop = (medianReactionMs - baseline.reactionMeanMs) / baseline.reactionSdMs
        let lapsePenalty = 0.3 * Double(lapses)
        return min(4, max(-2, reactionDrop + lapsePenalty))
    }

    static func updatedCorrection(currentCorrection: Double, measuredDrop: Double, predictedDrop: Double) -> Double {
        let learningRate = 0.4
        let newCorrection = currentCorrection + learningRate * (measuredDrop - predictedDrop)
        return min(2.5, max(-1.5, newCorrection))
    }

    static func state(performanceDrop: Double, feeling: Double) -> DetectorState {
        let illusionIndex = performanceDrop - feeling
        if performanceDrop > performanceThreshold && illusionIndex > illusionThreshold {
            return .illusion
        }
        if performanceDrop > performanceThreshold {
            return .awareFatigue
        }
        if feeling >= 1 {
            return .overestimatedFatigue
        }
        return .okay
    }

    static func snapshot(
        hoursAwake: Double,
        hourOfDay: Double,
        sleepDebtHours: Double,
        personalCorrection: Double,
        feeling: Double
    ) -> DetectorSnapshot {
        let homeostatic = homeostaticPressure(hoursAwake: hoursAwake, sleepDebtHours: sleepDebtHours)
        let circadian = circadianPart(hourOfDay: hourOfDay)
        let performanceDrop = homeostatic + circadian + personalCorrection
        return DetectorSnapshot(
            hoursAwake: hoursAwake,
            homeostaticPressure: homeostatic,
            circadianPart: circadian,
            personalCorrection: personalCorrection,
            performanceDrop: performanceDrop,
            feeling: feeling,
            illusionIndex: performanceDrop - feeling,
            state: state(performanceDrop: performanceDrop, feeling: feeling)
        )
    }
}
