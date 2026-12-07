import Foundation

struct PersonalBaseline: Codable, Equatable {
    var reactionMeanMs: Double
    var reactionSdMs: Double
    var kssMean: Double
    var kssSd: Double
    var restedChecksUsed: Int

    static let starting = PersonalBaseline(
        reactionMeanMs: 285,
        reactionSdMs: 28,
        kssMean: 3.4,
        kssSd: 1.2,
        restedChecksUsed: 0
    )

    static let minimumRestedChecks = 5

    static func calibrated(from checks: [CheckRecord]) -> PersonalBaseline? {
        let restedChecks = checks.filter { $0.isRested }
        guard restedChecks.count >= minimumRestedChecks else { return nil }
        let reactionTimes = restedChecks.map { $0.medianReactionMs }
        let sleepinessRatings = restedChecks.map { Double($0.kss) }
        return PersonalBaseline(
            reactionMeanMs: average(of: reactionTimes),
            reactionSdMs: max(10, standardDeviation(of: reactionTimes)),
            kssMean: average(of: sleepinessRatings),
            kssSd: max(0.5, standardDeviation(of: sleepinessRatings)),
            restedChecksUsed: restedChecks.count
        )
    }

    private static func average(of values: [Double]) -> Double {
        values.reduce(0, +) / Double(values.count)
    }

    private static func standardDeviation(of values: [Double]) -> Double {
        let mean = average(of: values)
        let squaredDifferences = values.map { ($0 - mean) * ($0 - mean) }
        return (squaredDifferences.reduce(0, +) / Double(max(1, values.count - 1))).squareRoot()
    }
}
