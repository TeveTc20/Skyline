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

    private var minuteOfDay: Double { city.minuteOfDay(offsetBy: offset) }
    private var dayBadge: String? { city.dayDifference(offsetBy: offset) }
    private var avail: CityTimezone.Availability { city.availability(offsetBy: offset) }
    private var isPinned: Bool { store.isPinned(city) }

    private var availColor: Color {
        switch avail {
        case .available: return .green
        case .fringe: return .orange
        case .sleeping: return .red
        }
    }

    var body: some View {
        if store.isCompact {
            compactRow
        } else {
            detailedRow
        }
    }

    // MARK: - Compact Row

    private var compactRow: some View {
        HStack(spacing: 8) {
            if isPinned {
                Image(systemName: "star.fill")
                    .font(.system(size: 7))
                    .foregroundColor(.yellow.opacity(0.7))
            }

            Text(city.flagEmoji)
                .font(.system(size: 13))

            Text(city.name)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.primary)
                .lineLimit(1)

            Circle()
                .fill(availColor)
                .frame(width: 5, height: 5)

            Text(city.abbreviation)
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundColor(TimeColorEngine.iconColor(for: minuteOfDay))
                .padding(.horizontal, 4)
                .padding(.vertical, 1)
                .background(Capsule().fill(TimeColorEngine.iconColor(for: minuteOfDay).opacity(0.1)))

            Spacer()

            if !city.isLocalTimezone {
                Text(city.differenceFromLocal())
                    .font(.system(size: 8, weight: .semibold, design: .rounded))
                    .foregroundColor(.secondary.opacity(0.4))
            }

            Text(city.formattedTime(offsetBy: offset))
                .font(.system(size: 14, weight: .light, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(TimeColorEngine.gradient(for: minuteOfDay))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.04), lineWidth: 0.5)
        )
        .contentShape(Rectangle())
        .onTapGesture { copyTime() }
        .contextMenu { contextMenuItems }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 6)
        .onAppear {
            withAnimation(.easeOut(duration: 0.25).delay(Double(index) * 0.03)) {
                appeared = true
            }
        }
    }

    // MARK: - Detailed Row

    private var detailedRow: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                // Flag
                Text(city.flagEmoji)
                    .font(.system(size: 18))

                // City info
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        if isPinned {
                            Image(systemName: "star.fill")
                                .font(.system(size: 8))
                                .foregroundColor(.yellow.opacity(0.7))
                        }

                        Text(city.name)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(TimeColorEngine.textColor(for: minuteOfDay))
                            .lineLimit(1)

                        Text(city.abbreviation)
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundColor(TimeColorEngine.iconColor(for: minuteOfDay))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(
                                Capsule().fill(TimeColorEngine.iconColor(for: minuteOfDay).opacity(0.12))
                            )
                            .help(city.fullTimezoneName)

                        if let badge = dayBadge {
                            Text(badge)
                                .font(.system(size: 8, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1.5)
                                .background(
                                    Capsule().fill(badge == "Tomorrow" ? Color.orange.opacity(0.8) : Color.purple.opacity(0.8))
                                )
                        }

                    }

                    HStack(spacing: 5) {
                        Circle().fill(availColor).frame(width: 6, height: 6)

                        Text(avail.rawValue)
                            .font(.system(size: 9, weight: .medium, design: .rounded))
                            .foregroundColor(availColor.opacity(0.8))

                        Text("\u{2022}")
                            .font(.system(size: 5))
                            .foregroundColor(.secondary.opacity(0.2))

                        Text(city.country)
                            .font(.system(size: 10, weight: .regular, design: .rounded))
                            .foregroundColor(TimeColorEngine.secondaryTextColor(for: minuteOfDay))

                        if !city.isLocalTimezone {
                            Text(city.differenceFromLocal())
                                .font(.system(size: 9, weight: .semibold, design: .rounded))
                                .foregroundColor(.secondary.opacity(0.5))
                        }
                    }
                }

                Spacer(minLength: 4)

                // Time + date
                VStack(alignment: .trailing, spacing: 2) {
                    Text(city.formattedTime(offsetBy: offset))
                        .font(.system(size: 20, weight: .light, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(TimeColorEngine.textColor(for: minuteOfDay))

                    Text(city.formattedDate(offsetBy: offset))
                        .font(.system(size: 10, weight: .regular, design: .rounded))
                        .foregroundColor(TimeColorEngine.secondaryTextColor(for: minuteOfDay))
                }

                // Delete / Copied
                ZStack {
                    if showCopied {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.green.opacity(0.7))
                            .transition(.scale.combined(with: .opacity))
                    } else if isHovered {
                        Button(action: onDelete) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary.opacity(0.5))
                        }
                        .buttonStyle(.plain)
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: 16)
                .animation(.easeInOut(duration: 0.15), value: isHovered)
                .animation(.easeInOut(duration: 0.15), value: showCopied)
            }

            // 24h day/night timeline bar
            DayNightBar(currentHour: city.hourFloat(offsetBy: offset))
                .padding(.top, 6)
                .padding(.horizontal, 2)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(TimeColorEngine.gradient(for: minuteOfDay))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(
                    isHovered ? Color.primary.opacity(0.1) : Color.primary.opacity(0.04),
                    lineWidth: 0.5
                )
        )
        .scaleEffect(isHovered ? 1.008 : 1.0)
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) { isHovered = hovering }
        }
        .onTapGesture { copyTime() }
        .contextMenu { contextMenuItems }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 8)
        .onAppear {
            withAnimation(.easeOut(duration: 0.35).delay(Double(index) * 0.05)) {
                appeared = true
            }
        }
    }

    // MARK: - Context Menu (right-click)

    @ViewBuilder
    private var contextMenuItems: some View {
        Button(action: { copyTime() }) {
            Label("Copy Time", systemImage: "doc.on.clipboard")
        }
        Button(action: { store.togglePin(city) }) {
            Label(isPinned ? "Unpin" : "Pin to Top", systemImage: isPinned ? "star.slash" : "star.fill")
        }
        Divider()
        Button(role: .destructive, action: onDelete) {
            Label("Remove", systemImage: "trash")
        }
    }

    private func copyTime() {
        let text = "\(city.flagEmoji) \(city.name) (\(city.abbreviation)): \(city.formattedTime(offsetBy: offset)) \u{2014} \(city.formattedDate(offsetBy: offset))"
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        withAnimation { showCopied = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation { showCopied = false }
        }
    }
}
