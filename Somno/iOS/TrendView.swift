import Charts
import SwiftUI

struct TrendPoint: Identifiable {
    let id = UUID()
    let date: Date
    let series: String
    let value: Double
}

struct TrendView: View {
    @EnvironmentObject private var store: DetectorStore

    private var lastTwelveHours: [TrendPoint] {
        let now = Date()
        let performanceName = String(localized: "Performance V(t)")
        let feelingName = String(localized: "Feeling P(t)")
        return stride(from: -12.0, through: 0.0, by: 0.25).flatMap { hoursBack -> [TrendPoint] in
            let date = now.addingTimeInterval(hoursBack * 3600)
            let snapshot = store.snapshot(at: date)
            return [
                TrendPoint(date: date, series: performanceName, value: min(3, max(-2, snapshot.performanceDrop))),
                TrendPoint(date: date, series: feelingName, value: min(3, max(-2, snapshot.feeling)))
            ]
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ScreenTitle(title: "Trends", subtitle: String(localized: "last 12 hours"))
                shiftChart
                sleepChart
            }
            .padding(18)
        }
        .background(SomnoColor.background.ignoresSafeArea())
    }

    private var shiftChart: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: "Performance and feeling")
            Chart {
                ForEach(lastTwelveHours) { point in
                    LineMark(
                        x: .value("Time", point.date),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(by: .value("Series", point.series))
                    .interpolationMethod(.catmullRom)
                }
                RuleMark(y: .value("Threshold", IllusionDetector.performanceThreshold))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .foregroundStyle(SomnoColor.alert)
            }
            .chartForegroundStyleScale([
                String(localized: "Performance V(t)"): SomnoColor.ink,
                String(localized: "Feeling P(t)"): SomnoColor.feeling
            ])
            .chartYScale(domain: -2...3)
            .frame(height: 210)
        }
        .card()
    }

    private var sleepChart: some View {
        let dailySleep = Array(store.health.dailySleepHours.enumerated())
        return VStack(alignment: .leading, spacing: 10) {
            SectionLabel(title: "Sleep over 14 days")
            Chart {
                ForEach(dailySleep, id: \.offset) { item in
                    BarMark(
                        x: .value("Day", item.offset),
                        y: .value("Hours", item.element)
                    )
                    .foregroundStyle(item.element < HealthSnapshot.sleepNeedHours ? SomnoColor.sleepLow : SomnoColor.sleepOk)
                    .cornerRadius(4)
                }
                RuleMark(y: .value("Need", HealthSnapshot.sleepNeedHours))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .foregroundStyle(SomnoColor.ink)
            }
            .chartXAxis(.hidden)
            .frame(height: 150)
            Text("The dashed line is your need of \(Format.oneDecimal(HealthSnapshot.sleepNeedHours)) h. Missing \(Format.oneDecimal(store.health.sleepDebtHours)) h.")
                .font(.somno(12))
                .foregroundStyle(SomnoColor.muted)
        }
        .card()
    }
}
