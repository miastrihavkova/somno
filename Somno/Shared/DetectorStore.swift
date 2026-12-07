import Foundation
import SwiftUI

final class DetectorStore: ObservableObject {
    @Published private(set) var health = HealthSnapshot.sample()
    @Published private(set) var checks: [CheckRecord] = []
    @Published private(set) var baseline = PersonalBaseline.starting
    @Published var usesSampleData = false {
        didSet {
            UserDefaults.standard.set(usesSampleData, forKey: sampleDataKey)
            Task { await refresh() }
        }
    }

    private let healthReader = HealthDataReader()
    private let startingCorrection = 0.1
    private let checksKey = "somno.checks"
    private let baselineKey = "somno.baseline"
    private let sampleDataKey = "somno.usesSampleData"

    init() {
        loadSavedData()
    }

    var currentSnapshot: DetectorSnapshot {
        snapshot(at: Date())
    }

    var latestCheck: CheckRecord? {
        checks.last
    }

    var shouldSuggestCheck: Bool {
        guard let latestCheck else { return true }
        let hoursSinceCheck = Date().timeIntervalSince(latestCheck.date) / 3600
        return hoursSinceCheck >= 3 && currentSnapshot.performanceDrop > 0.8
    }

    @MainActor
    func refresh() async {
        if usesSampleData {
            health = HealthSnapshot.sample()
        } else {
            health = await readRealHealthData() ?? HealthSnapshot.sample()
        }
        NotificationManager.notifyIfIllusion(currentSnapshot)
    }

    func snapshot(at date: Date) -> DetectorSnapshot {
        let hoursAwake = max(0, date.timeIntervalSince(health.wakeTime) / 3600)
        let check = lastCheck(before: date)
        let feeling = check.map { IllusionDetector.feeling(kss: $0.kss, baseline: baseline) } ?? 0
        let correction = check?.correctionAfter ?? startingCorrection
        return IllusionDetector.snapshot(
            hoursAwake: hoursAwake,
            hourOfDay: Self.hourOfDay(date),
            sleepDebtHours: health.sleepDebtHours,
            personalCorrection: correction,
            feeling: feeling
        )
    }

    func lastCheck(before date: Date) -> CheckRecord? {
        checks.last { $0.date <= date }
    }

    @discardableResult
    func saveCheck(kss: Int, testResult: ReactionTestResult, isRested: Bool) -> DetectorSnapshot {
        let now = Date()
        let before = snapshot(at: now)
        let measuredDrop = IllusionDetector.measuredPerformanceDrop(
            medianReactionMs: testResult.medianReactionMs,
            lapses: testResult.lapses,
            baseline: baseline
        )
        let newCorrection = IllusionDetector.updatedCorrection(
            currentCorrection: before.personalCorrection,
            measuredDrop: measuredDrop,
            predictedDrop: before.performanceDrop
        )
        let record = CheckRecord(
            date: now,
            kss: kss,
            medianReactionMs: testResult.medianReactionMs,
            lapses: testResult.lapses,
            falseStarts: testResult.falseStarts,
            isRested: isRested,
            correctionAfter: newCorrection
        )
        checks.append(record)
        if let calibratedBaseline = PersonalBaseline.calibrated(from: checks) {
            baseline = calibratedBaseline
        }
        saveData()
        let after = snapshot(at: now)
        NotificationManager.notifyIfIllusion(after)
        return after
    }

    func deleteAllChecks() {
        checks = []
        baseline = .starting
        saveData()
    }

    private func readRealHealthData() async -> HealthSnapshot? {
        guard healthReader.isHealthDataAvailable else { return nil }
        do {
            try await healthReader.requestAccess()
            return try await healthReader.readSnapshot()
        } catch {
            return nil
        }
    }

    private func loadSavedData() {
        let defaults = UserDefaults.standard
        usesSampleData = defaults.bool(forKey: sampleDataKey)
        if let data = defaults.data(forKey: checksKey),
           let savedChecks = try? JSONDecoder().decode([CheckRecord].self, from: data) {
            checks = savedChecks.sorted { $0.date < $1.date }
        }
        if let data = defaults.data(forKey: baselineKey),
           let savedBaseline = try? JSONDecoder().decode(PersonalBaseline.self, from: data) {
            baseline = savedBaseline
        }
    }

    private func saveData() {
        let defaults = UserDefaults.standard
        if let data = try? JSONEncoder().encode(checks) {
            defaults.set(data, forKey: checksKey)
        }
        if let data = try? JSONEncoder().encode(baseline) {
            defaults.set(data, forKey: baselineKey)
        }
    }

    static func hourOfDay(_ date: Date) -> Double {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return Double(parts.hour ?? 0) + Double(parts.minute ?? 0) / 60
    }
}
