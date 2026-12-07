import SwiftUI

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SomnoColor.card, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .shadow(color: SomnoColor.alert.opacity(0.08), radius: 13, y: 6)
    }
}

extension View {
    func card() -> some View {
        modifier(CardStyle())
    }
}

struct SectionLabel: View {
    let title: LocalizedStringKey

    var body: some View {
        Text(title)
            .font(.somno(13, weight: .bold))
            .foregroundStyle(SomnoColor.muted)
    }
}

struct ScreenTitle: View {
    let title: LocalizedStringKey
    var subtitle: String? = nil

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            Text(title)
                .font(.somno(32, weight: .heavy))
                .foregroundStyle(SomnoColor.ink)
            Spacer()
            if let subtitle {
                Text(subtitle)
                    .font(.somno(13))
                    .foregroundStyle(SomnoColor.muted)
            }
        }
    }
}

struct StatusCard: View {
    let state: DetectorState
    let showsCheckHint: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text(state.kicker.uppercased())
                    .font(.somno(12, weight: .bold))
                    .kerning(1)
                    .foregroundStyle(state.color)
                Text(state.title)
                    .font(.somno(23, weight: .bold))
                Text(state.message)
                    .font(.somno(15))
                Text(state.advice)
                    .font(.somno(13))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.white, in: Capsule())
                if showsCheckHint {
                    Text("Check recommended")
                        .font(.somno(12, weight: .semibold))
                        .foregroundStyle(SomnoColor.alert)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 5)
                        .overlay(Capsule().stroke(SomnoColor.alert, lineWidth: 1))
                }
            }
            Spacer(minLength: 0)
            HeartMascot(state: state)
                .frame(width: 72, height: 72)
        }
        .foregroundStyle(SomnoColor.ink)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(state.softColor, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

struct IllusionGauge: View {
    let value: Double

    private func fraction(of number: Double) -> CGFloat {
        CGFloat((min(3, max(-3, number)) + 3) / 6)
    }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geometry in
                let width = geometry.size.width
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(LinearGradient(
                            colors: [SomnoColor.overSoft, SomnoColor.okSoft, SomnoColor.alertSoft, SomnoColor.alert],
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .frame(height: 10)
                    Capsule()
                        .fill(SomnoColor.alert)
                        .frame(width: 2, height: 22)
                        .offset(x: fraction(of: IllusionDetector.illusionThreshold) * width - 1)
                    Circle()
                        .fill(Color.white)
                        .overlay(Circle().stroke(SomnoColor.alert, lineWidth: 3))
                        .frame(width: 20, height: 20)
                        .offset(x: fraction(of: value) * width - 10)
                        .animation(.easeInOut, value: value)
                }
                .frame(height: 24)
            }
            .frame(height: 24)
            HStack {
                Text("feeling worse")
                Spacer()
                Text("threshold").foregroundStyle(SomnoColor.alert)
                Spacer()
                Text("performance worse")
            }
            .font(.somno(11))
            .foregroundStyle(SomnoColor.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Illusion index"))
        .accessibilityValue(Text(Format.signed(value)))
    }
}

struct NormalBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(SomnoColor.line).frame(height: 6)
                Capsule().fill(SomnoColor.okSoft).frame(width: width / 3, height: 6).offset(x: width / 3)
                Circle()
                    .fill(SomnoColor.ink)
                    .frame(width: 12, height: 12)
                    .offset(x: CGFloat((min(3, max(-3, value)) + 3) / 6) * width - 6)
            }
        }
        .frame(height: 12)
    }
}

struct HealthMetric: View {
    let systemImage: String
    let title: LocalizedStringKey
    let value: String
    let note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label(title, systemImage: systemImage)
                .font(.somno(12))
                .foregroundStyle(SomnoColor.muted)
            Text(value)
                .font(.somno(18, weight: .semibold))
                .monospacedDigit()
            Text(note)
                .font(.somno(11))
                .foregroundStyle(SomnoColor.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
