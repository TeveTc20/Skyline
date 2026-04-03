import SwiftUI

/// A thin 24h timeline bar showing day/night zones with a glowing current-time marker
struct DayNightBar: View {
    let currentHour: Double // 0-24 float

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack(alignment: .leading) {
                // Background gradient showing 24h day/night cycle
                Canvas { context, size in
                    let segmentWidth = size.width / 24.0

                    for hour in 0..<24 {
                        let x = Double(hour) * segmentWidth
                        let rect = CGRect(x: x, y: 0, width: segmentWidth + 1, height: size.height)
                        let color = colorForHour(Double(hour))
                        context.fill(Path(rect), with: .color(color))
                    }
                }
                .clipShape(Capsule())

                // Current time marker
                let markerX = (currentHour / 24.0) * w
                Circle()
                    .fill(Color.white)
                    .frame(width: h + 2, height: h + 2)
                    .shadow(color: .white.opacity(0.6), radius: 3, x: 0, y: 0)
                    .shadow(color: .black.opacity(0.3), radius: 1, x: 0, y: 0)
                    .offset(x: markerX - (h + 2) / 2)
            }
        }
        .frame(height: 5)
    }

    private func colorForHour(_ hour: Double) -> Color {
        switch hour {
        case 5..<7:   return Color(red: 0.45, green: 0.65, blue: 0.85).opacity(0.7)   // dawn
        case 7..<9:   return Color(red: 0.7, green: 0.82, blue: 0.92).opacity(0.7)    // morning
        case 9..<17:  return Color(red: 0.95, green: 0.88, blue: 0.5).opacity(0.7)    // day
        case 17..<19: return Color(red: 0.95, green: 0.6, blue: 0.35).opacity(0.7)    // golden
        case 19..<21: return Color(red: 0.5, green: 0.35, blue: 0.65).opacity(0.7)    // dusk
        default:      return Color(red: 0.15, green: 0.15, blue: 0.3).opacity(0.7)    // night
        }
    }
}
