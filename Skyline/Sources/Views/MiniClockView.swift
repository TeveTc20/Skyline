import SwiftUI

/// Tiny elegant analog clock face
struct MiniClockView: View {
    let hour: Double // 0-24
    let minuteOfDay: Double

    private var hourAngle: Double {
        let h = hour.truncatingRemainder(dividingBy: 12)
        let m = (minuteOfDay.truncatingRemainder(dividingBy: 60))
        return (h + m / 60.0) * 30.0 // 360/12 = 30 degrees per hour
    }

    private var minuteAngle: Double {
        let m = minuteOfDay.truncatingRemainder(dividingBy: 60)
        return m * 6.0 // 360/60 = 6 degrees per minute
    }

    var body: some View {
        Canvas { context, size in
            let cx = size.width / 2
            let cy = size.height / 2
            let r = min(cx, cy) - 1.5

            // Clock face
            let faceRect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
            context.fill(Path(ellipseIn: faceRect), with: .color(.primary.opacity(0.06)))
            context.stroke(Path(ellipseIn: faceRect), with: .color(.primary.opacity(0.15)), lineWidth: 0.8)

            // Hour ticks
            for i in 0..<12 {
                let angle = Double(i) * 30.0 - 90
                let rad = angle * .pi / 180
                let inner = i % 3 == 0 ? r * 0.7 : r * 0.8
                var tick = Path()
                tick.move(to: CGPoint(x: cx + cos(rad) * inner, y: cy + sin(rad) * inner))
                tick.addLine(to: CGPoint(x: cx + cos(rad) * (r - 1), y: cy + sin(rad) * (r - 1)))
                context.stroke(tick, with: .color(.primary.opacity(i % 3 == 0 ? 0.4 : 0.15)), lineWidth: i % 3 == 0 ? 1.0 : 0.5)
            }

            // Hour hand
            let hRad = (hourAngle - 90) * .pi / 180
            var hourHand = Path()
            hourHand.move(to: CGPoint(x: cx, y: cy))
            hourHand.addLine(to: CGPoint(x: cx + cos(hRad) * r * 0.5, y: cy + sin(hRad) * r * 0.5))
            context.stroke(hourHand, with: .color(.primary.opacity(0.7)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))

            // Minute hand
            let mRad = (minuteAngle - 90) * .pi / 180
            var minHand = Path()
            minHand.move(to: CGPoint(x: cx, y: cy))
            minHand.addLine(to: CGPoint(x: cx + cos(mRad) * r * 0.72, y: cy + sin(mRad) * r * 0.72))
            context.stroke(minHand, with: .color(.primary.opacity(0.5)), style: StrokeStyle(lineWidth: 0.8, lineCap: .round))

            // Center dot
            let dotR: CGFloat = 1.5
            context.fill(Path(ellipseIn: CGRect(x: cx - dotR, y: cy - dotR, width: dotR * 2, height: dotR * 2)), with: .color(.primary.opacity(0.6)))
        }
    }
}
