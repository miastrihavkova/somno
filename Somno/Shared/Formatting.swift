import Foundation

enum Format {
    static func signed(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        let sign = rounded > 0 ? "+" : (rounded < 0 ? "−" : "")
        return sign + abs(rounded).formatted(.number.precision(.fractionLength(1)))
    }

    static func oneDecimal(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)))
    }

    static func hoursAndMinutes(_ hours: Double) -> String {
        let totalMinutes = max(0, Int((hours * 60).rounded()))
        return String(format: "%d h %02d min", totalMinutes / 60, totalMinutes % 60)
    }

    static func milliseconds(_ value: Double) -> String {
        "\(Int(value.rounded())) ms"
    }
}
