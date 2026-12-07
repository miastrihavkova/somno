import SwiftUI

struct WatchCheckView: View {
    @EnvironmentObject private var store: DetectorStore
    @Environment(\.dismiss) private var dismiss

    @StateObject private var engine = ReactionTestEngine(durationSeconds: 20)
    @State private var chosenKss: Int?
    @State private var finalSnapshot: DetectorSnapshot?
    @State private var finalResult: ReactionTestResult?

    var body: some View {
        Group {
            if let finalSnapshot, let finalResult {
                resultView(snapshot: finalSnapshot, result: finalResult)
            } else if chosenKss != nil {
                ReactionTestView(
                    engine: engine,
                    targetSize: 44,
                    areaColor: Color.white.opacity(0.08),
                    targetColor: SomnoColor.watchAlert,
                    hintColor: .secondary,
                    startHint: "Tap to start. Then tap the circle."
                )
            } else {
                sleepinessGrid
            }
        }
        .onReceive(engine.$result) { result in
            guard let result, let kss = chosenKss, finalResult == nil else { return }
            finalResult = result
            finalSnapshot = store.saveCheck(kss: kss, testResult: result, isRested: false)
        }
    }

    private var sleepinessGrid: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Sleepiness now?")
                    .font(.somno(15, weight: .semibold))
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                    ForEach(KssScale.values, id: \.self) { value in
                        Button {
                            chosenKss = value
                        } label: {
                            Text("\(value)")
                                .font(.somno(17, weight: .bold))
                                .frame(maxWidth: .infinity, minHeight: 36)
                        }
                        .buttonStyle(.bordered)
                        .clipShape(Circle())
                    }
                }
                Text("1 alert, 9 fighting sleep")
                    .font(.somno(11))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func resultView(snapshot: DetectorSnapshot, result: ReactionTestResult) -> some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Reaction")
                    .font(.somno(12))
                    .foregroundStyle(.secondary)
                Text(Format.milliseconds(result.medianReactionMs))
                    .font(.somno(30, weight: .semibold))
                    .monospacedDigit()
                Text("lapses: \(result.lapses) · normal \(Int(store.baseline.reactionMeanMs)) ms")
                    .font(.somno(11))
                    .foregroundStyle(.secondary)
                Text(snapshot.state.title)
                    .font(.somno(15, weight: .semibold))
                    .foregroundStyle(snapshot.state.watchColor)
                    .multilineTextAlignment(.center)
                Button("Done") {
                    dismiss()
                }
            }
        }
    }
}
