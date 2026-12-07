import SwiftUI

struct ReactionTestView: View {
    @ObservedObject var engine: ReactionTestEngine
    let targetSize: CGFloat
    let areaColor: Color
    let targetColor: Color
    let hintColor: Color
    let startHint: LocalizedStringKey

    @State private var isTouching = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(areaColor)

                if engine.phase == .ready {
                    Text(startHint)
                        .font(.somno(15))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(hintColor)
                        .padding()
                }

                if engine.phase == .targetVisible {
                    Circle()
                        .fill(targetColor)
                        .frame(width: targetSize, height: targetSize)
                        .background(Circle().fill(targetColor.opacity(0.18)).frame(width: targetSize * 1.4, height: targetSize * 1.4))
                        .position(
                            x: engine.targetPosition.x * geometry.size.width,
                            y: engine.targetPosition.y * geometry.size.height
                        )
                }

                if engine.showsTooEarly {
                    VStack {
                        Spacer()
                        Text("Too early, wait for the circle")
                            .font(.somno(13, weight: .semibold))
                            .foregroundStyle(targetColor)
                            .padding(.bottom, 12)
                    }
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard !isTouching else { return }
                        isTouching = true
                        engine.handleTouch()
                    }
                    .onEnded { _ in
                        isTouching = false
                    }
            )
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Attention test area"))
        .accessibilityAddTraits(.isButton)
    }
}
