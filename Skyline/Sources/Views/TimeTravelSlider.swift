import SwiftUI

struct TimeTravelSlider: View {
    @ObservedObject var store: TimezoneStore

    private var offsetLabel: String {
        let total = Int(store.timeTravelOffset)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        if hours == 0 && minutes == 0 {
            return "Now"
        }
        if minutes == 0 {
            return "+\(hours)h"
        }
        return "+\(hours)h \(minutes)m"
    }

    private var isActive: Bool {
        store.timeTravelOffset != 0
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: isActive ? "clock.badge.checkmark" : "clock.arrow.2.circlepath")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(isActive ? .accentColor : .secondary)

                    Text("Time Travel")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(isActive ? .accentColor : .secondary)
                }

                Spacer()

                Text(offsetLabel)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(isActive ? .accentColor : .secondary.opacity(0.5))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(isActive ? Color.accentColor.opacity(0.1) : Color.clear)
                    )

                if isActive {
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            store.resetTimeTravel()
                        }
                    }) {
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 9, weight: .bold))
                            Text("Reset")
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.accentColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(Color.accentColor.opacity(0.1))
                        )
                    }
                    .buttonStyle(.plain)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: isActive)

            // Slider
            HStack(spacing: 8) {
                Text("Now")
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary.opacity(0.4))

                Slider(
                    value: Binding(
                        get: { store.timeTravelOffset },
                        set: { store.timeTravelOffset = $0 }
                    ),
                    in: 0...86400,
                    step: 900
                )
                .controlSize(.small)
                .tint(isActive ? .accentColor : nil)

                Text("+24h")
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary.opacity(0.4))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isActive ? Color.accentColor.opacity(0.03) : Color.primary.opacity(0.02))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(isActive ? Color.accentColor.opacity(0.1) : Color.clear, lineWidth: 0.5)
        )
        .animation(.easeInOut(duration: 0.2), value: isActive)
    }
}
