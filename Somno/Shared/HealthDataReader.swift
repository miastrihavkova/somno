import Foundation
import HealthKit

struct HealthSnapshot {
    var lastSleepHours: Double
    var wakeTime: Date
    var sleepDebtHours: Double
    var dailySleepHours: [Double]
    var heartRate: Double?
    var heartRateVariability: Double?
    var isSampleData: Bool

    static let sleepNeedHours = 7.5

    static func sample(now: Date = Date()) -> HealthSnapshot {
        let dailySleepHours = [7.1, 6.4, 7.8, 7.0, 6.6, 7.2, 6.8, 5.9, 7.4, 6.2, 6.8, 6.9, 7.0, 4.9]
        return HealthSnapshot(
            lastSleepHours: 4.9,
            wakeTime: now.addingTimeInterval(-13 * 3600),
            sleepDebtHours: sleepDebt(from: dailySleepHours),
            dailySleepHours: dailySleepHours,
            heartRate: 74,
            heartRateVariability: 34,
            isSampleData: true
        )
    }

    static func sleepDebt(from dailySleepHours: [Double]) -> Double {
        let missingHours = dailySleepHours.reduce(0) { total, hours in total + (sleepNeedHours - hours) }
        return max(0, missingHours)
    }
}

final class HealthDataReader {
    private let healthStore = HKHealthStore()

    var isHealthDataAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    func requestAccess() async throws {
        let typesToRead: Set<HKObjectType> = [
            HKCategoryType(.sleepAnalysis),
            HKQuantityType(.heartRate),
            HKQuantityType(.heartRateVariabilitySDNN)
        ]
        try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
    }

    func readSnapshot(now: Date = Date()) async throws -> HealthSnapshot? {
        let fifteenDaysAgo = now.addingTimeInterval(-15 * 24 * 3600)
        let sleepIntervals = try await asleepIntervals(from: fifteenDaysAgo, to: now)
        guard let wakeTime = sleepIntervals.map(\.end).max() else { return nil }

        let dailySleepHours = sleepHoursPerDay(intervals: sleepIntervals, numberOfDays: 14, now: now)
        let lastSleepHours = hoursOfSleep(in: sleepIntervals, from: wakeTime.addingTimeInterval(-16 * 3600), to: wakeTime)
        let heartRate = try await latestValue(of: HKQuantityType(.heartRate), unit: HKUnit.count().unitDivided(by: .minute()))
        let heartRateVariability = try await latestValue(of: HKQuantityType(.heartRateVariabilitySDNN), unit: .secondUnit(with: .milli))

        return HealthSnapshot(
            lastSleepHours: lastSleepHours,
            wakeTime: wakeTime,
            sleepDebtHours: HealthSnapshot.sleepDebt(from: dailySleepHours),
            dailySleepHours: dailySleepHours,
            heartRate: heartRate,
            heartRateVariability: heartRateVariability,
            isSampleData: false
        )
    }

    private func asleepIntervals(from start: Date, to end: Date) async throws -> [DateInterval] {
        let datePredicate = HKQuery.predicateForSamples(withStart: start, end: end)
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.categorySample(type: HKCategoryType(.sleepAnalysis), predicate: datePredicate)],
            sortDescriptors: [SortDescriptor(\.startDate)]
        )
        let samples = try await descriptor.result(for: healthStore)
        let asleepValues = Set(HKCategoryValueSleepAnalysis.allAsleepValues.map(\.rawValue))
        let asleepSamples = samples.filter { asleepValues.contains($0.value) }
        let intervals = asleepSamples.map { DateInterval(start: $0.startDate, end: $0.endDate) }
        return mergeOverlapping(intervals)
    }

    // iPhone and Watch can both record the same night, so overlapping parts count once
    private func mergeOverlapping(_ intervals: [DateInterval]) -> [DateInterval] {
        let sortedIntervals = intervals.sorted { $0.start < $1.start }
        var mergedIntervals: [DateInterval] = []
        for interval in sortedIntervals {
            if let lastInterval = mergedIntervals.last, interval.start <= lastInterval.end {
                let longerEnd = max(lastInterval.end, interval.end)
                mergedIntervals[mergedIntervals.count - 1] = DateInterval(start: lastInterval.start, end: longerEnd)
            } else {
                mergedIntervals.append(interval)
            }
        }
        return mergedIntervals
    }

    private func hoursOfSleep(in intervals: [DateInterval], from start: Date, to end: Date) -> Double {
        let window = DateInterval(start: start, end: end)
        let seconds = intervals.compactMap { $0.intersection(with: window)?.duration }.reduce(0, +)
        return seconds / 3600
    }

    // one "night" runs from 18:00 to 18:00, so day sleep after a night shift is counted too
    private func sleepHoursPerDay(intervals: [DateInterval], numberOfDays: Int, now: Date) -> [Double] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: now)
        return (0..<numberOfDays).reversed().map { daysAgo in
            let dayStart = calendar.date(byAdding: .day, value: -daysAgo, to: startOfToday) ?? startOfToday
            let windowEnd = dayStart.addingTimeInterval(18 * 3600)
            let windowStart = windowEnd.addingTimeInterval(-24 * 3600)
            return hoursOfSleep(in: intervals, from: windowStart, to: windowEnd)
        }
    }

    private func latestValue(of type: HKQuantityType, unit: HKUnit) async throws -> Double? {
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: type)],
            sortDescriptors: [SortDescriptor(\.endDate, order: .reverse)],
            limit: 1
        )
        let samples = try await descriptor.result(for: healthStore)
        return samples.first?.quantity.doubleValue(for: unit)
    }
}
