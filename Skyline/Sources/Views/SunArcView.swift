import SwiftUI

/// Visual sun/moon arc showing day progress
struct SunArcView: View {
    let hourFloat: Double // 0-24

    private var progress: Double {
        hourFloat / 24.0
    }

    private var isDaytime: Bool {
        hourFloat >= 6 && hourFloat < 20
    }

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let arcH = h * 0.7
            let baseline = h * 0.85

            // Draw the arc path
            var arcPath = Path()
            let steps = 50
            for i in 0...steps {
                let t = Double(i) / Double(steps)
                let x = t * w
                let y = baseline - sin(t * .pi) * arcH
                if i == 0 {
                    arcPath.move(to: CGPoint(x: x, y: y))
                } else {
                    arcPath.addLine(to: CGPoint(x: x, y: y))
                }
            }
            context.stroke(arcPath, with: .color(.primary.opacity(0.08)), lineWidth: 1)

            // Horizon line
            var horizon = Path()
            horizon.move(to: CGPoint(x: 0, y: baseline))
            horizon.addLine(to: CGPoint(x: w, y: baseline))
            context.stroke(horizon, with: .color(.primary.opacity(0.06)), style: StrokeStyle(lineWidth: 0.5, dash: [3, 3]))

            // Dawn/dusk markers
            let dawnX = (6.0 / 24.0) * w
            let duskX = (20.0 / 24.0) * w

            var dawnLine = Path()
            dawnLine.move(to: CGPoint(x: dawnX, y: baseline - 2))
            dawnLine.addLine(to: CGPoint(x: dawnX, y: baseline + 2))
            context.stroke(dawnLine, with: .color(.orange.opacity(0.3)), lineWidth: 1)

            var duskLine = Path()
            duskLine.move(to: CGPoint(x: duskX, y: baseline - 2))
            duskLine.addLine(to: CGPoint(x: duskX, y: baseline + 2))
            context.stroke(duskLine, with: .color(.orange.opacity(0.3)), lineWidth: 1)

            // Sun/Moon position
            let sunX = progress * w
            let sunY = baseline - sin(progress * .pi) * arcH
            let sunR: CGFloat = 5

            if isDaytime {
                // Sun glow
                let glowRect = CGRect(x: sunX - sunR * 2.5, y: sunY - sunR * 2.5, width: sunR * 5, height: sunR * 5)
                context.fill(Path(ellipseIn: glowRect), with: .color(Color.yellow.opacity(0.15)))

                // Sun
                let sunRect = CGRect(x: sunX - sunR, y: sunY - sunR, width: sunR * 2, height: sunR * 2)
                context.fill(Path(ellipseIn: sunRect), with: .linearGradient(
                    Gradient(colors: [Color.yellow, Color.orange]),
                    startPoint: CGPoint(x: sunX, y: sunY - sunR),
                    endPoint: CGPoint(x: sunX, y: sunY + sunR)
                ))
            } else {
                // Moon glow
                let glowRect = CGRect(x: sunX - sunR * 2, y: sunY - sunR * 2, width: sunR * 4, height: sunR * 4)
                context.fill(Path(ellipseIn: glowRect), with: .color(Color.blue.opacity(0.1)))

                // Moon
                let moonRect = CGRect(x: sunX - sunR, y: sunY - sunR, width: sunR * 2, height: sunR * 2)
                context.fill(Path(ellipseIn: moonRect), with: .linearGradient(
                    Gradient(colors: [Color(red: 0.8, green: 0.85, blue: 0.95), Color(red: 0.6, green: 0.65, blue: 0.8)]),
                    startPoint: CGPoint(x: sunX, y: sunY - sunR),
                    endPoint: CGPoint(x: sunX, y: sunY + sunR)
                ))
                // Moon shadow
                let shadowRect = CGRect(x: sunX - sunR * 0.3, y: sunY - sunR * 0.8, width: sunR * 1.4, height: sunR * 1.8)
                context.fill(Path(ellipseIn: shadowRect), with: .color(Color(red: 0.15, green: 0.15, blue: 0.3).opacity(0.5)))
            }

            // Time labels
            let labelY = h - 1
            let labels = [("6AM", 6.0/24.0), ("12PM", 12.0/24.0), ("6PM", 18.0/24.0)]
            for (text, frac) in labels {
                let x = frac * w
                context.draw(
                    Text(text)
                        .font(.system(size: 7, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary.opacity(0.3)),
                    at: CGPoint(x: x, y: labelY),
                    anchor: .bottom
                )
            }
        }
    }
}
