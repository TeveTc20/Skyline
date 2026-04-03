import SwiftUI

enum TimeOfDay {
    case dawn      // 5 AM - 8 AM
    case morning   // 8 AM - 12 PM
    case day       // 12 PM - 5 PM
    case golden    // 5 PM - 8 PM
    case dusk      // 8 PM - 10 PM
    case night     // 10 PM - 5 AM

    static func from(minuteOfDay: Double) -> TimeOfDay {
        let hour = minuteOfDay / 60.0
        switch hour {
        case 5..<8: return .dawn
        case 8..<12: return .morning
        case 12..<17: return .day
        case 17..<20: return .golden
        case 20..<22: return .dusk
        default: return .night
        }
    }
}

struct TimeColorEngine {
    static func gradient(for minuteOfDay: Double) -> LinearGradient {
        let tod = TimeOfDay.from(minuteOfDay: minuteOfDay)
        let colors: [Color]

        switch tod {
        case .dawn:
            colors = [
                Color(red: 0.45, green: 0.75, blue: 0.88).opacity(0.18),
                Color(red: 0.6, green: 0.82, blue: 0.92).opacity(0.12)
            ]
        case .morning:
            colors = [
                Color(red: 0.55, green: 0.85, blue: 0.95).opacity(0.10),
                Color(red: 0.9, green: 0.92, blue: 0.7).opacity(0.08)
            ]
        case .day:
            colors = [
                Color(red: 1.0, green: 0.95, blue: 0.7).opacity(0.08),
                Color(red: 1.0, green: 0.92, blue: 0.65).opacity(0.06)
            ]
        case .golden:
            colors = [
                Color(red: 1.0, green: 0.6, blue: 0.3).opacity(0.16),
                Color(red: 0.95, green: 0.4, blue: 0.45).opacity(0.12)
            ]
        case .dusk:
            colors = [
                Color(red: 0.4, green: 0.25, blue: 0.6).opacity(0.16),
                Color(red: 0.2, green: 0.15, blue: 0.45).opacity(0.14)
            ]
        case .night:
            colors = [
                Color(red: 0.12, green: 0.12, blue: 0.35).opacity(0.18),
                Color(red: 0.08, green: 0.08, blue: 0.28).opacity(0.16)
            ]
        }

        return LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
    }

    static func textColor(for minuteOfDay: Double) -> Color {
        return .primary
    }

    static func secondaryTextColor(for minuteOfDay: Double) -> Color {
        return .secondary
    }

    static func icon(for minuteOfDay: Double) -> String {
        let tod = TimeOfDay.from(minuteOfDay: minuteOfDay)
        switch tod {
        case .dawn: return "sunrise.fill"
        case .morning: return "sun.and.horizon.fill"
        case .day: return "sun.max.fill"
        case .golden: return "sunset.fill"
        case .dusk: return "moon.haze.fill"
        case .night: return "moon.stars.fill"
        }
    }

    static func iconColor(for minuteOfDay: Double) -> Color {
        let tod = TimeOfDay.from(minuteOfDay: minuteOfDay)
        switch tod {
        case .dawn: return Color(red: 0.45, green: 0.78, blue: 0.9)
        case .morning: return Color(red: 0.95, green: 0.75, blue: 0.2)
        case .day: return Color(red: 1.0, green: 0.82, blue: 0.2)
        case .golden: return Color(red: 1.0, green: 0.55, blue: 0.25)
        case .dusk: return Color(red: 0.65, green: 0.45, blue: 0.85)
        case .night: return Color(red: 0.5, green: 0.5, blue: 0.9)
        }
    }
}
