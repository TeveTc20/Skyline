import SwiftUI

struct TimeTravelSlider: View {
    @ObservedObject var store: TimezoneStore

    private var isActive: Bool { store.timeTravelOffset != 0 }

    private var offsetLabel: String {
        let total = Int(store.timeTravelOffset)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        if hours == 0 && minutes == 0 { return "Now" }
        if minutes == 0 { return "+\(hours)h" }
        return "+\(hours)h \(minutes)m"
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text("Time Travel")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(isActive ? .accentColor : .secondary)

                Spacer()

                Text(offsetLabel)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(isActive ? .accentColor : .secondary.opacity(0.5))

                if isActive {
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            store.resetTimeTravel()
                        }
                    }) {
                        Text("Reset")
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundColor(.accentColor)
                    }
                    .buttonStyle(.plain)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.15), value: isActive)

            Slider(
                value: Binding(
                    get: { store.timeTravelOffset },
                    set: { store.timeTravelOffset = $0 }
                ),
                in: 0...86400,
                step: 900
            )
            .controlSize(.small)
        }
        .padding(.vertical, 6)
    }
}
