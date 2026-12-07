import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: DetectorStore
    @Binding var selectedTab: AppTab

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            let snapshot = store.snapshot(at: context.date)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ScreenTitle(title: "Today", subtitle: context.date.formatted(date: .omitted, time: .shortened))
                    StatusCard(state: snapshot.state, showsCheckHint: store.shouldSuggestCheck)
                    illusionCard(snapshot)
                    HStack(spacing: 12) {
                        valueCard(
                            title: "Performance V(t)",
                            value: snapshot.performanceDrop,
                            verdict: snapshot.performanceDrop > IllusionDetector.performanceThreshold
                                ? String(localized: "below your normal")
                                : String(localized: "within your normal"),
                            isAlert: snapshot.performanceDrop > IllusionDetector.performanceThreshold
                        )
                        valueCard(
                            title: "Feeling P(t)",
                            value: snapshot.feeling,
                            verdict: snapshot.feeling >= 1
                                ? String(localized: "sleepier than usual")
                                : String(localized: "within your normal"),
                            isAlert: false
                        )
                    }
                    lastCheckCard(now: context.date)
                    healthCard(snapshot, now: context.date)
                }
                .padding(18)
            }
            .background(SomnoColor.background.ignoresSafeArea())
            .refreshable { await store.refresh() }
        }
    }

    private func illusionCard(_ snapshot: DetectorSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                SectionLabel(title: "Illusion index I(t)")
                Spacer()
                Text(Format.signed(snapshot.illusionIndex))
                    .font(.somno(34, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(snapshot.state == .illusion ? SomnoColor.alert : SomnoColor.ink)
            }
            IllusionGauge(value: snapshot.illusionIndex)
        }
        .card()
    }

    private func valueCard(title: LocalizedStringKey, value: Double, verdict: String, isAlert: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(title: title)
            Text("\(Format.signed(value)) σ")
                .font(.somno(22, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(isAlert ? SomnoColor.alert : SomnoColor.ink)
            Text(verdict)
                .font(.somno(12))
                .foregroundStyle(SomnoColor.muted)
            NormalBar(value: value)
                .padding(.top, 4)
        }
        .card()
    }

    private func lastCheckCard(now: Date) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                SectionLabel(title: "Last check")
                if let latestCheck = store.latestCheck {
                    let duration = Format.hoursAndMinutes(now.timeIntervalSince(latestCheck.date) / 3600)
                    Text("\(duration) ago, sleepiness \(latestCheck.kss)/9")
                        .font(.somno(13))
                } else {
                    Text("No check yet")
                        .font(.somno(13))
                }
            }
            Spacer()
            Button {
                selectedTab = .check
            } label: {
                Text("Check")
                    .font(.somno(16, weight: .bold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 11)
                    .background(SomnoColor.alert, in: Capsule())
                    .foregroundStyle(.white)
                    .shadow(color: SomnoColor.alert.opacity(0.3), radius: 8, y: 4)
            }
        }
        .card()
    }

    private func healthCard(_ snapshot: DetectorSnapshot, now: Date) -> some View {
        let health = store.health
        let hour = DetectorStore.hourOfDay(now)
        let isBiologicalNight = hour >= 1 && hour <= 7
        let noData = String(localized: "no data")
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionLabel(title: "From Apple Health")
                Spacer()
                if health.isSampleData {
                    Text("Sample data")
                        .font(.somno(11, weight: .semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(SomnoColor.awareSoft, in: Capsule())
                        .foregroundStyle(SomnoColor.aware)
                }
            }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 14) {
                HealthMetric(
                    systemImage: "moon.zzz",
                    title: "Last sleep",
                    value: Format.hoursAndMinutes(health.lastSleepHours),
                    note: String(localized: "need \(Format.oneDecimal(HealthSnapshot.sleepNeedHours)) h")
                )
                HealthMetric(
                    systemImage: "calendar",
                    title: "Sleep debt (14 days)",
                    value: "\(Format.oneDecimal(health.sleepDebtHours)) h",
                    note: String(localized: "missing sleep")
                )
                HealthMetric(
                    systemImage: "sun.max",
                    title: "Awake",
                    value: Format.hoursAndMinutes(snapshot.hoursAwake),
                    note: String(localized: "since waking up")
                )
                HealthMetric(
                    systemImage: "moon.stars",
                    title: "Biological night",
                    value: isBiologicalNight ? String(localized: "yes") : String(localized: "no"),
                    note: String(localized: "low point around 4:30")
                )
                HealthMetric(
                    systemImage: "heart",
                    title: "Heart rate",
                    value: health.heartRate.map { "\(Int($0.rounded())) bpm" } ?? noData,
                    note: String(localized: "latest value")
                )
                HealthMetric(
                    systemImage: "waveform.path.ecg",
                    title: "HRV",
                    value: health.heartRateVariability.map { "\(Int($0.rounded())) ms" } ?? noData,
                    note: String(localized: "latest value")
                )
            }
        }
        .card()
    }
}
