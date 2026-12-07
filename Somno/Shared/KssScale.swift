import Foundation

enum KssScale {
    static let values = Array(1...9)

    static func label(for value: Int) -> String {
        switch value {
        case 1: return String(localized: "extremely alert")
        case 2: return String(localized: "very alert")
        case 3: return String(localized: "alert")
        case 4: return String(localized: "rather alert")
        case 5: return String(localized: "neither alert nor sleepy")
        case 6: return String(localized: "some signs of sleepiness")
        case 7: return String(localized: "sleepy, no effort to stay awake")
        case 8: return String(localized: "sleepy, some effort to stay awake")
        default: return String(localized: "very sleepy, fighting sleep")
        }
    }
}
