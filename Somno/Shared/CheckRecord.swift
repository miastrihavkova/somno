import Foundation

struct CheckRecord: Codable, Identifiable {
    var id = UUID()
    let date: Date
    let kss: Int
    let medianReactionMs: Double
    let lapses: Int
    let falseStarts: Int
    let isRested: Bool
    let correctionAfter: Double
}

struct ReactionTestResult {
    let medianReactionMs: Double
    let lapses: Int
    let falseStarts: Int
    let reactionCount: Int

    init(reactionTimesMs: [Double], falseStarts: Int) {
        let sortedTimes = reactionTimesMs.sorted()
        medianReactionMs = sortedTimes.isEmpty ? 600 : sortedTimes[sortedTimes.count / 2]
        lapses = reactionTimesMs.filter { $0 > IllusionDetector.lapseThresholdMs }.count
        self.falseStarts = falseStarts
        reactionCount = reactionTimesMs.count
    }
}
