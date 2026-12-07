import SwiftUI

struct HeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 64
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale)
        }
        var path = Path()
        path.move(to: point(32, 55))
        path.addCurve(to: point(7, 23), control1: point(20, 46), control2: point(7, 37))
        path.addCurve(to: point(20, 9), control1: point(7, 15), control2: point(13, 9))
        path.addCurve(to: point(32, 16), control1: point(25, 9), control2: point(29, 12))
        path.addCurve(to: point(44, 9), control1: point(35, 12), control2: point(39, 9))
        path.addCurve(to: point(57, 23), control1: point(51, 9), control2: point(57, 15))
        path.addCurve(to: point(32, 55), control1: point(57, 37), control2: point(44, 46))
        path.closeSubpath()
        return path
    }
}

struct HeartbeatShape: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 64
        var path = Path()
        guard let firstPoint = points.first else { return path }
        path.move(to: CGPoint(x: rect.minX + firstPoint.x * scale, y: rect.minY + firstPoint.y * scale))
        for point in points.dropFirst() {
            path.addLine(to: CGPoint(x: rect.minX + point.x * scale, y: rect.minY + point.y * scale))
        }
        return path
    }
}

extension DetectorState {
    var heartbeatPoints: [CGPoint] {
        switch self {
        case .okay, .overestimatedFatigue:
            return [CGPoint(x: 14, y: 31), CGPoint(x: 22, y: 31), CGPoint(x: 25, y: 24), CGPoint(x: 29, y: 38),
                    CGPoint(x: 33, y: 20), CGPoint(x: 36, y: 31), CGPoint(x: 50, y: 31)]
        case .illusion:
            return [CGPoint(x: 14, y: 31), CGPoint(x: 23, y: 31), CGPoint(x: 25, y: 28), CGPoint(x: 28, y: 33),
                    CGPoint(x: 31, y: 29), CGPoint(x: 34, y: 31), CGPoint(x: 48, y: 31)]
        case .awareFatigue:
            return [CGPoint(x: 14, y: 32), CGPoint(x: 25, y: 32), CGPoint(x: 27, y: 30), CGPoint(x: 29, y: 32),
                    CGPoint(x: 50, y: 32)]
        }
    }
}

struct StateBadge: View {
    let state: DetectorState
    let scale: CGFloat

    var body: some View {
        switch state {
        case .illusion:
            badgeCircle(symbol: "!", color: SomnoColor.alert)
        case .overestimatedFatigue:
            badgeCircle(symbol: "?", color: state.color)
        case .okay:
            Image(systemName: "sparkle")
                .font(.system(size: 12 * scale, weight: .bold))
                .foregroundStyle(state.color)
        case .awareFatigue:
            Text(verbatim: "z z")
                .font(.system(size: 9 * scale, weight: .heavy, design: .rounded))
                .foregroundStyle(state.color)
        }
    }

    private func badgeCircle(symbol: String, color: Color) -> some View {
        Circle()
            .fill(color)
            .frame(width: 14 * scale, height: 14 * scale)
            .overlay(
                Text(verbatim: symbol)
                    .font(.system(size: 10 * scale, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            )
    }
}

struct HeartMascot: View {
    let state: DetectorState
    var heartFill: Color = .white
    var lineColor: Color? = nil

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let scale = size / 64
            let strokeColor = lineColor ?? state.color
            ZStack {
                HeartShape().fill(heartFill)
                HeartShape().stroke(strokeColor, style: StrokeStyle(lineWidth: 2.4 * scale, lineJoin: .round))
                HeartbeatShape(points: state.heartbeatPoints)
                    .stroke(strokeColor, style: StrokeStyle(lineWidth: 2.6 * scale, lineCap: .round, lineJoin: .round))
                StateBadge(state: state, scale: scale)
                    .position(x: 53 * scale, y: 11 * scale)
            }
            .frame(width: size, height: size)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
