import SwiftUI

struct CheckView: View {
    enum Step {
        case intro
        case sleepiness
        case test
        case result
    }

    @EnvironmentObject private var store: DetectorStore
    @Binding var selectedTab: AppTab

    @StateObject private var engine = ReactionTestEngine(durationSeconds: 30)
    @State private var step = Step.intro
    @State private var chosenKss: Int?
    @State private var isCalibrationCheck = false
    @State private var finalSnapshot: DetectorSnapshot?
    @State private var finalResult: ReactionTestResult?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                switch step {
                case .intro: introSection
                case .sleepiness: sleepinessSection
                case .test: testSection
                case .result: resultSection
                }
            }
            .padding(18)
        }
        .scrollDisabled(step == .test)
        .background(SomnoColor.background.ignoresSafeArea())
        .onReceive(engine.$result) { result in
            guard step == .test, let result, let kss = chosenKss else { return }
            finalResult = result
            finalSnapshot = store.saveCheck(kss: kss, testResult: result, isRested: isCalibrationCheck)
            step = .result
        }
    }

    private var introSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            ScreenTitle(title: "Check", subtitle: String(localized: "under 1 minute"))
            VStack(alignment: .leading, spacing: 12) {
                Text("One tap to rate how sleepy you feel, then 30 seconds of tapping the circle as soon as it appears.")
                    .font(.somno(15))
                Text("I compare the result with your own normal, not with other people.")
                    .font(.somno(13))
                    .foregroundStyle(SomnoColor.muted)
                Toggle("Calibration check (I am rested)", isOn: $isCalibrationCheck)
                    .font(.somno(14))
                Button {
                    engine.reset()
                    chosenKss = nil
                    step = .sleepiness
                } label: {
                    Text("Start check")
                        .font(.somno(16, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(SomnoColor.alert, in: Capsule())
                        .foregroundStyle(.white)
                }
            }
            .card()
        }
    }

    private var sleepinessSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScreenTitle(title: "Check", subtitle: String(localized: "step 1 of 2"))
            Text("How sleepy do you feel right now?")
                .font(.somno(16, weight: .semibold))
            ForEach(KssScale.values, id: \.self) { value in
                Button {
                    chosenKss = value
                    step = .test
                } label: {
                    HStack(spacing: 12) {
                        Text("\(value)")
                            .font(.somno(16, weight: .bold))
                            .frame(width: 28)
                        Text(KssScale.label(for: value))
                            .font(.somno(14))
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.white, in: Capsule())
                    .overlay(Capsule().stroke(SomnoColor.line, lineWidth: 1))
                }
                .foregroundStyle(SomnoColor.ink)
            }
        }
    }

    private var testSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScreenTitle(title: "Check", subtitle: String(localized: "step 2 of 2"))
            ProgressView(value: engine.progress)
                .tint(SomnoColor.alert)
            ReactionTestView(
                engine: engine,
                targetSize: 84,
                areaColor: .white,
                targetColor: SomnoColor.alert,
                hintColor: SomnoColor.muted,
                startHint: "Tap here to start. Then tap the circle as soon as it appears."
            )
            .frame(height: 380)
        }
    }

    @ViewBuilder
    private var resultSection: some View {
        if let finalSnapshot, let finalResult {
            VStack(alignment: .leading, spacing: 14) {
                ScreenTitle(title: "Done")
                StatusCard(state: finalSnapshot.state, showsCheckHint: false)
                VStack(spacing: 10) {
                    resultRow("Reaction time (median)", Format.milliseconds(finalResult.medianReactionMs))
                    resultRow("Your normal", Format.milliseconds(store.baseline.reactionMeanMs))
                    resultRow("Lapses over 355 ms", "\(finalResult.lapses)")
                    resultRow("Early taps", "\(finalResult.falseStarts)")
                    resultRow("Sleepiness", "\(chosenKss ?? 0)/9")
                    resultRow("Illusion index", Format.signed(finalSnapshot.illusionIndex))
                }
                .card()
                Button {
                    step = .intro
                    selectedTab = .today
                } label: {
                    Text("Done")
                        .font(.somno(16, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(SomnoColor.ink, in: Capsule())
                        .foregroundStyle(.white)
                }
            }
        }
    }

    private func resultRow(_ title: LocalizedStringKey, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(SomnoColor.muted)
            Spacer()
            Text(value).fontWeight(.semibold).monospacedDigit()
        }
        .font(.somno(14))
    }
}
