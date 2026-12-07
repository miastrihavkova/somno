import SwiftUI

struct IllusionRing: View {
    let index: Double
    let color: Color

    var body: some View {
        let fraction = CGFloat((min(3, max(-3, index)) + 3) / 6)
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.15), lineWidth: 9)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(color, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 1) {
                Text(Format.signed(index))
                    .font(.somno(26, weight: .semibold))
                    .monospacedDigit()
                Text("illusion index")
                    .font(.somno(10))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct WatchHomeView: View {
    @EnvironmentObject private var store: DetectorStore

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            let snapshot = store.snapshot(at: context.date)
            ScrollView {
                VStack(spacing: 8) {
                    IllusionRing(index: snapshot.illusionIndex, color: snapshot.state.watchColor)
                        .frame(width: 104, height: 104)
                    HeartMascot(
                        state: snapshot.state,
                        heartFill: Color.white.opacity(0.1),
                        lineColor: snapshot.state.watchColor
                    )
                    .frame(width: 36, height: 36)
                    Text(snapshot.state.title)
                        .font(.somno(15, weight: .semibold))
                        .foregroundStyle(snapshot.state.watchColor)
                        .multilineTextAlignment(.center)
                    NavigationLink {
                        WatchCheckView()
                    } label: {
                        Text(store.shouldSuggestCheck ? "Got a minute? Check" : "Check")
                            .font(.somno(15, weight: .semibold))
                    }
                    .tint(snapshot.state.watchColor)
                }
            }
        }
        .navigationTitle("Somno")
    }
}
