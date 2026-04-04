import SwiftUI

struct SunArcView: View {
    let hourFloat: Double

    private var progress: Double { hourFloat / 24.0 }
    private var isDaytime: Bool { hourFloat >= 6 && hourFloat < 20 }

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let arcH = h * 0.65
            let baseline = h * 0.82

            // Arc
            var arcPath = Path()
            let steps = 48
            for i in 0...steps {
                let t = Double(i) / Double(steps)
                let x = t * w
                let y = baseline - sin(t * .pi) * arcH
                if i == 0 { arcPath.move(to: CGPoint(x: x, y: y)) }
                else { arcPath.addLine(to: CGPoint(x: x, y: y)) }
            }
            context.stroke(arcPath, with: .color(.primary.opacity(0.06)), lineWidth: 0.8)

            // Horizon
            var horizon = Path()
            horizon.move(to: CGPoint(x: 0, y: baseline))
            horizon.addLine(to: CGPoint(x: w, y: baseline))
            context.stroke(horizon, with: .color(.primary.opacity(0.04)), style: StrokeStyle(lineWidth: 0.5, dash: [2, 3]))

            // Sun/Moon
            let sunX = progress * w
            let sunY = baseline - sin(progress * .pi) * arcH
            let r: CGFloat = 4

            if isDaytime {
                let glow = CGRect(x: sunX - r * 2.5, y: sunY - r * 2.5, width: r * 5, height: r * 5)
                context.fill(Path(ellipseIn: glow), with: .color(Color.yellow.opacity(0.12)))
                let sun = CGRect(x: sunX - r, y: sunY - r, width: r * 2, height: r * 2)
                context.fill(Path(ellipseIn: sun), with: .linearGradient(
                    Gradient(colors: [Color.yellow.opacity(0.9), Color.orange.opacity(0.8)]),
                    startPoint: CGPoint(x: sunX, y: sunY - r),
                    endPoint: CGPoint(x: sunX, y: sunY + r)
                ))
            } else {
                let glow = CGRect(x: sunX - r * 2, y: sunY - r * 2, width: r * 4, height: r * 4)
                context.fill(Path(ellipseIn: glow), with: .color(Color.blue.opacity(0.06)))
                let moon = CGRect(x: sunX - r, y: sunY - r, width: r * 2, height: r * 2)
                context.fill(Path(ellipseIn: moon), with: .color(Color(red: 0.75, green: 0.8, blue: 0.9).opacity(0.8)))
            }
        }
    }
}
