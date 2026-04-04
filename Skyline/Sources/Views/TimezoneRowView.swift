import SwiftUI
import AppKit

struct TimezoneRowView: View {
    let city: CityTimezone
    let offset: TimeInterval
    let index: Int
    let onDelete: () -> Void

    @ObservedObject var store: TimezoneStore
    @State private var isHovered = false
    @State private var appeared = false
    @State private var showCopied = false
    @State private var isExpanded = false

    private var minuteOfDay: Double { city.minuteOfDay(offsetBy: offset) }
    private var isPinned: Bool { store.isPinned(city) }
    private var avail: CityTimezone.Availability { city.availability(offsetBy: offset) }

    private var availColor: Color {
        switch avail {
        case .available: return .green
        case .fringe: return .orange
        case .sleeping: return .red
        }
    }

    // Minutes until next hour in this city's timezone
    private var minutesToNextHour: Int {
        var cal = Calendar.current
        cal.timeZone = city.timeZone
        let date = Date().addingTimeInterval(offset)
        let minute = cal.component(.minute, from: date)
        return 60 - minute
    }

    // Progress through current time-of-day period (0-1)
    private var periodProgress: Double {
        let hour = minuteOfDay / 60.0
        switch TimeOfDay.from(minuteOfDay: minuteOfDay) {
        case .dawn: return (hour - 5) / 3       // 5-8
        case .morning: return (hour - 8) / 4    // 8-12
        case .day: return (hour - 12) / 5       // 12-17
        case .golden: return (hour - 17) / 3    // 17-20
        case .dusk: return (hour - 20) / 2      // 20-22
        case .night:
            if hour >= 22 { return (hour - 22) / 7 }
            return (hour + 2) / 7               // 22-5
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Main row
            HStack(spacing: 12) {
                // Flag
                Text(city.flagEmoji)
                    .font(.system(size: 22))

                // City info
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        if isPinned {
                            Image(systemName: "star.fill")
                                .font(.system(size: 7))
                                .foregroundColor(.orange.opacity(0.5))
                        }

                        Text(city.name)
                            .font(.system(size: 13.5, weight: .medium, design: .rounded))
                            .foregroundColor(.primary)
                            .lineLimit(1)

                        Text(city.abbreviation)
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(.blue.opacity(0.7))
                            .help(city.fullTimezoneName)

                        if let badge = city.dayDifference(offsetBy: offset) {
                            Text(badge)
                                .font(.system(size: 9, weight: .semibold, design: .rounded))
                                .foregroundColor(badge == "Tomorrow" ? .orange : .purple)
                        }
                    }

                    // Subtitle
                    HStack(spacing: 5) {
                        Circle().fill(availColor).frame(width: 5, height: 5)

                        Text(avail.rawValue)
                            .font(.system(size: 9.5, weight: .medium, design: .rounded))
                            .foregroundColor(availColor)

                        if !city.isLocalTimezone {
                            Text("\u{00B7}")
                                .font(.system(size: 8))
                                .foregroundColor(.secondary.opacity(0.4))

                            Text(city.differenceFromLocal())
                                .font(.system(size: 9.5, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Spacer(minLength: 8)

                // Time-of-day progress ring + icon
                ZStack {
                    Circle()
                        .stroke(Color.primary.opacity(0.1), lineWidth: 1.5)
                        .frame(width: 22, height: 22)

                    Circle()
                        .trim(from: 0, to: periodProgress)
                        .stroke(
                            TimeColorEngine.iconColor(for: minuteOfDay).opacity(0.8),
                            style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
                        )
                        .frame(width: 22, height: 22)
                        .rotationEffect(.degrees(-90))

                    Image(systemName: TimeColorEngine.icon(for: minuteOfDay))
                        .font(.system(size: 8))
                        .foregroundColor(TimeColorEngine.iconColor(for: minuteOfDay))
                }

                // Time + date
                VStack(alignment: .trailing, spacing: 3) {
                    Text(city.formattedTime(offsetBy: offset))
                        .font(.system(size: 22, weight: .ultraLight, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.primary)

                    Text(city.formattedDate(offsetBy: offset))
                        .font(.system(size: 9.5, design: .rounded))
                        .foregroundColor(.secondary)
                }

                // Actions
                ZStack {
                    if showCopied {
                        Image(systemName: "checkmark")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.green.opacity(0.5))
                            .transition(.scale.combined(with: .opacity))
                    } else if isHovered {
                        Button(action: onDelete) {
                            Image(systemName: "xmark")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.secondary.opacity(0.5))
                        }
                        .buttonStyle(.plain)
                        .transition(.opacity)
                    }
                }
                .frame(width: 16)
                .animation(.easeOut(duration: 0.12), value: isHovered)
                .animation(.easeOut(duration: 0.12), value: showCopied)
            }

            // Day/night timeline bar
            DayNightBar(currentHour: city.hourFloat(offsetBy: offset))
                .padding(.top, 8)
                .padding(.horizontal, 4)

            // Expanded details
            if isExpanded {
                expandedSection
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isHovered ? Color.primary.opacity(0.03) : Color.clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    isHovered ? Color.primary.opacity(0.06) : Color.clear,
                    lineWidth: 0.5
                )
        )
        .contentShape(Rectangle())
        .onHover { h in
            withAnimation(.easeOut(duration: 0.12)) { isHovered = h }
        }
        .onTapGesture { copyTime() }
        .onTapGesture(count: 2) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                isExpanded.toggle()
            }
        }
        .contextMenu {
            Button(action: { copyTime() }) {
                Label("Copy Time", systemImage: "doc.on.clipboard")
            }
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            }) {
                Label(isExpanded ? "Collapse" : "Details", systemImage: isExpanded ? "chevron.up" : "chevron.down")
            }
            Button(action: { store.togglePin(city) }) {
                Label(isPinned ? "Unpin" : "Pin to Top", systemImage: isPinned ? "star.slash" : "star.fill")
            }
            Divider()
            Button(role: .destructive, action: onDelete) {
                Label("Remove", systemImage: "trash")
            }
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 6)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85).delay(Double(index) * 0.04)) {
                appeared = true
            }
        }
    }

    // MARK: - Expanded Details

    private var expandedSection: some View {
        VStack(spacing: 8) {
            Divider().opacity(0.3).padding(.top, 6)

            HStack(spacing: 0) {
                // Left column
                VStack(alignment: .leading, spacing: 6) {
                    detailRow(icon: "clock.fill", label: "Full timezone", value: city.fullTimezoneName)
                    detailRow(icon: "globe", label: "UTC offset", value: city.utcOffsetString())
                    detailRow(icon: "timer", label: "Next hour in", value: "\(minutesToNextHour)m")
                }

                Spacer()

                // Right column
                VStack(alignment: .trailing, spacing: 6) {
                    detailRow(icon: "mappin", label: "Country", value: city.country)
                    detailRow(icon: "tag", label: "Zone ID", value: city.timeZoneIdentifier.split(separator: "/").last.map(String.init) ?? "")
                    if city.isDST {
                        detailRow(icon: "sun.max.trianglebadge.exclamationmark", label: "DST", value: "Active")
                    }
                }
            }
        }
        .padding(.top, 2)
    }

    private func detailRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 8))
                .foregroundColor(.secondary.opacity(0.5))
                .frame(width: 12)

            Text(value)
                .font(.system(size: 9.5, weight: .regular, design: .rounded))
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
    }

    private func copyTime() {
        let text = "\(city.flagEmoji) \(city.name) (\(city.abbreviation)): \(city.formattedTime(offsetBy: offset)) \u{2014} \(city.formattedDate(offsetBy: offset))"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        withAnimation(.spring()) { showCopied = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation(.spring()) { showCopied = false }
        }
    }
}
