import SwiftUI

struct LocalTimeHeaderView: View {
    @ObservedObject var store: TimezoneStore

    private var localMinute: Double {
        var cal = Calendar.current
        cal.timeZone = .current
        let date = store.currentDate.addingTimeInterval(store.timeTravelOffset)
        let h = cal.component(.hour, from: date)
        let m = cal.component(.minute, from: date)
        return Double(h * 60 + m)
    }

    private var localHourFloat: Double {
        localMinute / 60.0
    }

    private var colonOpacity: Double {
        let second = Calendar.current.component(.second, from: store.currentDate)
        return second % 2 == 0 ? 1.0 : 0.3
    }

    private var timeComponents: (hours: String, minutes: String) {
        let time = CityTimezone.localFormattedTime(offsetBy: store.timeTravelOffset)
        let parts = time.split(separator: ":")
        return (String(parts.first ?? "00"), String(parts.last ?? "00"))
    }

    var body: some View {
        VStack(spacing: 4) {
            // Sun arc
            SunArcView(hourFloat: localHourFloat)
                .frame(height: 28)
                .padding(.horizontal, 20)
                .padding(.top, 4)

            // Big time with pulsing colon
            HStack(spacing: 0) {
                Text(timeComponents.hours)
                    .font(.system(size: 46, weight: .ultraLight, design: .rounded))
                    .monospacedDigit()

                Text(":")
                    .font(.system(size: 42, weight: .ultraLight, design: .rounded))
                    .opacity(store.timeTravelOffset == 0 ? colonOpacity : 1.0)
                    .animation(.easeInOut(duration: 0.3), value: colonOpacity)

                Text(timeComponents.minutes)
                    .font(.system(size: 46, weight: .ultraLight, design: .rounded))
                    .monospacedDigit()

                if store.timeTravelOffset == 0 {
                    Text(CityTimezone.localFormattedSeconds())
                        .font(.system(size: 16, weight: .thin, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.secondary.opacity(0.4))
                        .padding(.leading, 2)
                        .padding(.bottom, -8)
                        .frame(width: 22, alignment: .leading)
                }
            }
            .foregroundColor(.primary)

            // Date + timezone info
            HStack(spacing: 0) {
                Text(CityTimezone.localFormattedDate(offsetBy: store.timeTravelOffset))
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)

                Text("  \u{2022}  ")
                    .font(.system(size: 7))
                    .foregroundColor(.secondary.opacity(0.25))

                Text(CityTimezone.localCityName)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)

                Text(" ")

                Text(CityTimezone.localAbbreviation)
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .foregroundColor(.accentColor.opacity(0.8))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1.5)
                    .background(
                        Capsule().fill(Color.accentColor.opacity(0.1))
                    )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(TimeColorEngine.gradient(for: localMinute))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.04), lineWidth: 0.5)
                )
        )
    }
}
