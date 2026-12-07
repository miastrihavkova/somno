import SwiftUI

extension DetectorState {
    var title: String {
        switch self {
        case .okay: return String(localized: "All good")
        case .illusion: return String(localized: "Illusion of adaptation")
        case .awareFatigue: return String(localized: "Fatigue you notice")
        case .overestimatedFatigue: return String(localized: "Overestimated fatigue")
        }
    }

    var message: String {
        switch self {
        case .okay: return String(localized: "Your feeling and your performance are both within your normal.")
        case .illusion: return String(localized: "You feel fine, but your performance is below your normal.")
        case .awareFatigue: return String(localized: "You feel tired and your performance confirms it.")
        case .overestimatedFatigue: return String(localized: "You feel tired, but your performance is holding up.")
        }
    }

    var advice: String {
        switch self {
        case .okay: return String(localized: "Carry on, I will let you know")
        case .illusion: return String(localized: "Consider a break or a second pair of eyes")
        case .awareFatigue: return String(localized: "Plan a 20 min nap")
        case .overestimatedFatigue: return String(localized: "Next check in 2 hours")
        }
    }

    var kicker: String {
        switch self {
        case .illusion: return String(localized: "Warning")
        case .awareFatigue: return String(localized: "Heads up")
        default: return String(localized: "Status")
        }
    }

    var color: Color {
        switch self {
        case .okay: return SomnoColor.ok
        case .illusion: return SomnoColor.alert
        case .awareFatigue: return SomnoColor.aware
        case .overestimatedFatigue: return SomnoColor.over
        }
    }

    var softColor: Color {
        switch self {
        case .okay: return SomnoColor.okSoft
        case .illusion: return SomnoColor.alertSoft
        case .awareFatigue: return SomnoColor.awareSoft
        case .overestimatedFatigue: return SomnoColor.overSoft
        }
    }

    var watchColor: Color {
        switch self {
        case .okay: return SomnoColor.watchOk
        case .illusion: return SomnoColor.watchAlert
        case .awareFatigue: return SomnoColor.watchAware
        case .overestimatedFatigue: return SomnoColor.watchOver
        }
    }
}
