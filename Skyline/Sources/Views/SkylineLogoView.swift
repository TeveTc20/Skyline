import SwiftUI

struct SkylineLogoView: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let cx = w / 2
            let scaleX = w / 18.0
            let scaleY = h / 18.0

            func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                CGPoint(x: x * scaleX, y: y * scaleY)
            }

            // Gradient
            let gradient = Gradient(colors: [
                Color(red: 0.3, green: 0.5, blue: 0.95),
                Color(red: 0.55, green: 0.35, blue: 0.9)
            ])

            // Upper arrow triangle
            var upper = Path()
            upper.move(to: p(9, 0.5))
            upper.addLine(to: p(3.5, 9.5))
            upper.addLine(to: p(9, 7.0))
            upper.addLine(to: p(14.5, 9.5))
            upper.closeSubpath()

            context.fill(upper, with: .linearGradient(
                gradient, startPoint: p(9, 0), endPoint: p(9, 18)
            ))

            // Lower-left triangle
            var lowerLeft = Path()
            lowerLeft.move(to: p(3.5, 9.5))
            lowerLeft.addLine(to: p(9, 17.5))
            lowerLeft.addLine(to: p(9, 7.0))
            lowerLeft.closeSubpath()

            context.fill(lowerLeft, with: .linearGradient(
                gradient, startPoint: p(9, 0), endPoint: p(9, 18)
            ))

            // Lower-right triangle
            var lowerRight = Path()
            lowerRight.move(to: p(14.5, 9.5))
            lowerRight.addLine(to: p(9, 17.5))
            lowerRight.addLine(to: p(9, 7.0))
            lowerRight.closeSubpath()

            context.fill(lowerRight, with: .linearGradient(
                Gradient(colors: [
                    Color(red: 0.25, green: 0.4, blue: 0.85),
                    Color(red: 0.45, green: 0.3, blue: 0.8)
                ]),
                startPoint: p(9, 0), endPoint: p(9, 18)
            ))

            // Globe leaf cutout (negative space)
            var cutout = Path()
            cutout.move(to: p(5.0, 5.0))
            cutout.addCurve(to: p(8.5, 9.0),
                           control1: p(4.0, 7.5),
                           control2: p(6.0, 9.5))
            cutout.addCurve(to: p(8.0, 3.5),
                           control1: p(10.0, 7.5),
                           control2: p(9.5, 4.5))
            cutout.closeSubpath()

            context.blendMode = .destinationOut
            context.fill(cutout, with: .color(.black))
        }
        .compositingGroup()
    }
}
