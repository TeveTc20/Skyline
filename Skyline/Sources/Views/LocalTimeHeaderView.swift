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

    private var localHourFloat: Double { localMinute / 60.0 }

    private var colonOpacity: Double {
        let second = Calendar.current.component(.second, from: store.currentDate)
        return second % 2 == 0 ? 1.0 : 0.2
    }

    private var timeComponents: (hours: String, minutes: String) {
        let time = CityTimezone.localFormattedTime(offsetBy: store.timeTravelOffset)
        let parts = time.split(separator: ":")
        return (String(parts.first ?? "00"), String(parts.last ?? "00"))
    }

    var body: some View {
        VStack(spacing: 8) {
            // Sun arc
            SunArcView(hourFloat: localHourFloat)
                .frame(height: 24)
                .padding(.horizontal, 16)

            // Big time
            HStack(spacing: 0) {
                Text(timeComponents.hours)
                    .font(.system(size: 54, weight: .ultraLight, design: .rounded))
                    .monospacedDigit()

                Text(":")
                    .font(.system(size: 48, weight: .ultraLight, design: .rounded))
                    .opacity(store.timeTravelOffset == 0 ? colonOpacity : 1.0)
                    .animation(.easeInOut(duration: 0.25), value: colonOpacity)

                Text(timeComponents.minutes)
                    .font(.system(size: 54, weight: .ultraLight, design: .rounded))
                    .monospacedDigit()

                if store.timeTravelOffset == 0 {
                    Text(CityTimezone.localFormattedSeconds())
                        .font(.system(size: 16, weight: .ultraLight, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.secondary.opacity(0.5))
                        .padding(.leading, 3)
                        .padding(.bottom, -12)
                        .frame(width: 22, alignment: .leading)
                }
            }
            .foregroundColor(.primary)

            // Date line
            HStack(spacing: 6) {
                Text(CityTimezone.localFormattedDate(offsetBy: store.timeTravelOffset))
                Text("\u{00B7}")
                    .foregroundColor(.secondary.opacity(0.4))
                Text(CityTimezone.localCityName)
                    .foregroundColor(.secondary)
                Text(CityTimezone.localAbbreviation)
                    .foregroundColor(.blue.opacity(0.7))
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
            }
            .font(.system(size: 11, weight: .regular, design: .rounded))
            .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}
