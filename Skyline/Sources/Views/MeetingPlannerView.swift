import SwiftUI

struct MeetingPlannerView: View {
    @ObservedObject var store: TimezoneStore

    var body: some View {
        if store.cities.count >= 2 {
            VStack(spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.6))

                    Text("Best Meeting Window")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary.opacity(0.6))

                    Spacer()

                    if let window = store.bestMeetingWindow {
                        HStack(spacing: 3) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 9))
                                .foregroundColor(.green.opacity(0.7))

                            Text(formatWindow(window))
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                                .foregroundColor(.primary.opacity(0.7))
                        }
                    } else {
                        HStack(spacing: 3) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 9))
                                .foregroundColor(.orange.opacity(0.7))

                            Text("No overlap found")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary.opacity(0.5))
                        }
                    }
                }

                // Visual timeline showing business hours overlap
                if store.cities.count >= 2 {
                    MeetingTimeline(cities: store.sortedCities, meetingWindow: store.bestMeetingWindow)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.primary.opacity(0.02))
            )
        }
    }

    private func formatWindow(_ window: (start: Int, end: Int)) -> String {
        let startStr = String(format: "%02d:00", window.start)
        let endStr = String(format: "%02d:00", window.end)
        let duration = window.end > window.start ? window.end - window.start : window.end + 24 - window.start
        return "\(startStr)-\(endStr) local (\(duration)h)"
    }
}

struct MeetingTimeline: View {
    let cities: [CityTimezone]
    let meetingWindow: (start: Int, end: Int)?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width

            ZStack(alignment: .leading) {
                // 24h background
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.primary.opacity(0.04))
                    .frame(height: 12)

                // Meeting window highlight
                if let window = meetingWindow {
                    let startFrac = CGFloat(window.start) / 24.0
                    let endFrac = CGFloat(window.end) / 24.0
                    let x = startFrac * w
                    let width = (endFrac - startFrac) * w

                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.green.opacity(0.2))
                        .frame(width: max(width, 2), height: 12)
                        .offset(x: x)
                }

                // Hour markers
                ForEach([0, 6, 12, 18], id: \.self) { hour in
                    let x = CGFloat(hour) / 24.0 * w
                    Rectangle()
                        .fill(Color.primary.opacity(0.08))
                        .frame(width: 0.5, height: 12)
                        .offset(x: x)
                }

                // Current local time marker
                let localHour = CityTimezone.localMinuteOfDay / 60.0
                let localX = CGFloat(localHour / 24.0) * w
                Rectangle()
                    .fill(Color.accentColor.opacity(0.6))
                    .frame(width: 1.5, height: 14)
                    .offset(x: localX - 0.75)
            }
            .frame(height: 14)

            // Hour labels
            HStack {
                Text("0")
                Spacer()
                Text("6")
                Spacer()
                Text("12")
                Spacer()
                Text("18")
                Spacer()
                Text("24")
            }
            .font(.system(size: 7, weight: .medium, design: .rounded))
            .foregroundColor(.secondary.opacity(0.3))
            .offset(y: 14)
        }
        .frame(height: 24)
    }
}
