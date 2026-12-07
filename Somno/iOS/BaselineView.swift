import SwiftUI

struct BaselineView: View {
    @EnvironmentObject private var store: DetectorStore

    var body: some View {
        NavigationStack {
            List {
                Section("Your normal") {
                    row("Reaction time", "\(Int(store.baseline.reactionMeanMs)) ± \(Int(store.baseline.reactionSdMs)) ms")
                    row("Sleepiness (KSS)", "\(Format.oneDecimal(store.baseline.kssMean)) ± \(Format.oneDecimal(store.baseline.kssSd))")
                    row("Calibration checks", String(localized: "\(store.baseline.restedChecksUsed) (min. \(PersonalBaseline.minimumRestedChecks))"))
                    row("Personal correction θ", Format.signed(store.currentSnapshot.personalCorrection))
                }
                Section("Warning thresholds") {
                    row("Performance V(t) above", "+\(Format.oneDecimal(IllusionDetector.performanceThreshold)) σ")
                    row("Illusion index I(t) above", "+\(Format.oneDecimal(IllusionDetector.illusionThreshold)) σ")
                }
                Section("Data") {
                    Toggle("Use sample data", isOn: $store.usesSampleData)
                    row("Source", store.health.isSampleData ? String(localized: "sample") : "Apple Health")
                }
                Section("Privacy") {
                    Text("Your data stays on your phone. Your employer sees nothing, not even summaries.")
                }
                Section {
                    Button("Delete all checks", role: .destructive) {
                        store.deleteAllChecks()
                    }
                } footer: {
                    Text("Not a medical device. A research prototype from a university course on translational neuroscience.")
                }
            }
            .font(.somno(15))
            .navigationTitle("Normal")
        }
    }

    private func row(_ title: LocalizedStringKey, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(SomnoColor.muted)
                .monospacedDigit()
        }
    }
}
