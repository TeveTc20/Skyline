import SwiftUI

/// Quick time converter: type a time and see it in all cities
struct TimeConverterView: View {
    @ObservedObject var store: TimezoneStore
    @State private var inputText: String = ""
    @State private var isExpanded = false
    @FocusState private var isFocused: Bool

    private var parsedHour: Int? {
        parseTimeInput(inputText)
    }

    private var conversions: [(CityTimezone, String)] {
        guard let hour = parsedHour else { return [] }
        // hour is in local timezone, convert to each city
        let localOffset = TimeZone.current.secondsFromGMT()
        return store.sortedCities.map { city in
            let cityOffset = city.timeZone.secondsFromGMT()
            let diff = cityOffset - localOffset
            var cityHour = hour + diff / 3600
            if cityHour < 0 { cityHour += 24 }
            if cityHour >= 24 { cityHour -= 24 }
            let timeStr = String(format: "%02d:00", cityHour)
            return (city, timeStr)
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            // Toggle header
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(isExpanded ? .accentColor : .secondary.opacity(0.5))

                    Text("Time Converter")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(isExpanded ? .accentColor : .secondary.opacity(0.5))

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.secondary.opacity(0.3))
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 8) {
                    // Input field
                    HStack(spacing: 8) {
                        Image(systemName: "clock")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary.opacity(0.5))

                        TextField("Type a time (e.g. 3pm, 15:00, 9am)", text: $inputText)
                            .textFieldStyle(.plain)
                            .font(.system(size: 12, design: .rounded))
                            .focused($isFocused)

                        if !inputText.isEmpty {
                            Button(action: { inputText = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary.opacity(0.4))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.primary.opacity(0.04))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(isFocused ? Color.accentColor.opacity(0.3) : Color.primary.opacity(0.06), lineWidth: 0.5)
                    )

                    // Results
                    if parsedHour != nil && !conversions.isEmpty {
                        VStack(spacing: 3) {
                            ForEach(conversions, id: \.0.id) { city, time in
                                HStack(spacing: 8) {
                                    Text(city.flagEmoji)
                                        .font(.system(size: 12))
                                    Text(city.name)
                                        .font(.system(size: 11, weight: .medium, design: .rounded))
                                        .foregroundColor(.primary)
                                        .lineLimit(1)

                                    Spacer()

                                    Text(time)
                                        .font(.system(size: 13, weight: .light, design: .rounded))
                                        .monospacedDigit()
                                        .foregroundColor(.primary.opacity(0.8))
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                            }
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    } else if !inputText.isEmpty && parsedHour == nil {
                        Text("Try: 3pm, 15:00, 9am, 14")
                            .font(.system(size: 10, design: .rounded))
                            .foregroundColor(.secondary.opacity(0.4))
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(isExpanded ? Color.primary.opacity(0.02) : Color.clear)
        )
        .animation(.easeInOut(duration: 0.2), value: parsedHour)
    }

    private func parseTimeInput(_ input: String) -> Int? {
        let s = input.trimmingCharacters(in: .whitespaces).lowercased()
        if s.isEmpty { return nil }

        // "3pm", "3 pm", "11am"
        if s.hasSuffix("pm") || s.hasSuffix("am") {
            let isPM = s.hasSuffix("pm")
            let numStr = s.replacingOccurrences(of: "pm", with: "").replacingOccurrences(of: "am", with: "").trimmingCharacters(in: .whitespaces)
            if let h = Int(numStr) {
                var hour = h
                if isPM && hour != 12 { hour += 12 }
                if !isPM && hour == 12 { hour = 0 }
                return hour >= 0 && hour < 24 ? hour : nil
            }
        }

        // "15:00", "3:00"
        if s.contains(":") {
            let parts = s.split(separator: ":")
            if let h = Int(parts.first ?? "") {
                return h >= 0 && h < 24 ? h : nil
            }
        }

        // Just a number "15", "3"
        if let h = Int(s), h >= 0 && h < 24 {
            return h
        }

        return nil
    }
}
