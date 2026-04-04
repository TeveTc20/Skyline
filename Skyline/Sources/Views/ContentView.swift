import SwiftUI
import AppKit

struct PopoverContentView: View {
    @ObservedObject var store: TimezoneStore
    var body: some View {
        ContentView(store: store)
            .background(VisualEffectBackground())
    }
}

struct VisualEffectBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = .behindWindow
        view.material = .popover
        view.state = .active
        return view
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

struct ContentView: View {
    @ObservedObject var store: TimezoneStore
    @State private var showShareConfirm = false

    var body: some View {
        VStack(spacing: 0) {
            // ── Header ──
            HStack {
                Image(systemName: "globe.desk")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.secondary.opacity(0.6))

                Text("Skyline")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary.opacity(0.8))

                Spacer()

                if !store.cities.isEmpty {
                    Button(action: { shareAll() }) {
                        Image(systemName: showShareConfirm ? "checkmark" : "square.on.square")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(showShareConfirm ? .green : .secondary.opacity(0.35))
                    }
                    .buttonStyle(.plain)
                    .help("Copy all times")
                    .frame(width: 28, height: 22)

                    Button(action: { store.cycleSortMode() }) {
                        Image(systemName: store.sortMode.icon)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Sort: \(store.sortMode.label)")
                    .frame(width: 28, height: 22)
                }

                Button(action: { NSApplication.shared.terminate(nil) }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.secondary.opacity(0.5))
                }
                .buttonStyle(.plain)
                .help("Quit")
                .frame(width: 22, height: 22)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 8)

            // ── Local time ──
            LocalTimeHeaderView(store: store)
                .padding(.horizontal, 18)
                .padding(.bottom, 12)

            // ── Search ──
            SearchBarView(store: store)
                .padding(.horizontal, 18)
                .padding(.bottom, 8)

            // ── City list ──
            cityListSection

            // ── Time Converter ──
            if store.searchText.isEmpty && !store.cities.isEmpty {
                TimeConverterView(store: store)
                    .padding(.horizontal, 4)
                    .padding(.bottom, 2)
            }

            // ── Time Travel ──
            if store.searchText.isEmpty {
                TimeTravelSlider(store: store)
                    .padding(.horizontal, 18)
                    .padding(.top, 2)
                    .padding(.bottom, 4)
            }

            // ── World stats ──
            if store.searchText.isEmpty && !store.cities.isEmpty {
                WorldStatsBar(store: store)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 4)
            }

            // ── Footer ──
            Button(action: {
                if let url = URL(string: "https://www.paypal.com/donate/?hosted_button_id=DMT73NQXDQ882") {
                    NSWorkspace.shared.open(url)
                }
            }) {
                HStack(spacing: 6) {
                    Text("\u{2615}")
                        .font(.system(size: 13))
                    Text("Support Skyline")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                }
                .foregroundColor(.accentColor.opacity(0.6))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.accentColor.opacity(0.06))
                )
            }
            .buttonStyle(.plain)
            .onHover { h in if h { NSCursor.pointingHand.push() } else { NSCursor.pop() } }
            .padding(.horizontal, 18)
            .padding(.bottom, 10)
        }
        .frame(width: 370)
    }

    @ViewBuilder
    private var cityListSection: some View {
        if !store.searchText.isEmpty && !store.searchResults.isEmpty {
            // search results visible
        } else if !store.searchText.isEmpty && store.searchResults.isEmpty {
            VStack(spacing: 10) {
                Text("No results")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary.opacity(0.4))
                Text("Try another city or country")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(.secondary.opacity(0.5))
            }
            .frame(maxWidth: .infinity).padding(.vertical, 40)
        } else if store.cities.isEmpty {
            VStack(spacing: 14) {
                Image(systemName: "globe.desk")
                    .font(.system(size: 32, weight: .ultraLight))
                    .foregroundColor(.secondary.opacity(0.2))
                Text("Add your first city")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary.opacity(0.4))
            }
            .frame(maxWidth: .infinity).padding(.vertical, 40)
        } else {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 5) {
                    ForEach(Array(store.sortedCities.enumerated()), id: \.element.id) { index, city in
                        TimezoneRowView(
                            city: city,
                            offset: store.timeTravelOffset,
                            index: index,
                            onDelete: {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    store.removeCity(city)
                                }
                            },
                            store: store
                        )
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
            }
            .frame(maxHeight: 400)
        }
    }

    private func shareAll() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(store.shareAllTimes(), forType: .string)
        withAnimation(.spring()) { showShareConfirm = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.spring()) { showShareConfirm = false }
        }
    }
}

// MARK: - World Stats

struct WorldStatsBar: View {
    @ObservedObject var store: TimezoneStore

    private var uniqueTimezones: Int {
        Set(store.cities.map { $0.timeZoneIdentifier }).count
    }

    private var awakeCount: Int {
        store.cities.filter { $0.availability() != .sleeping }.count
    }

    private var timeSpan: String {
        guard store.cities.count >= 2 else { return "" }
        let offsets = store.cities.map { $0.differenceHours() }
        let span = (offsets.max() ?? 0) - (offsets.min() ?? 0)
        return "\(Int(abs(span)))h span"
    }

    var body: some View {
        HStack(spacing: 0) {
            statItem(value: "\(store.cities.count)", label: "cities")
            Spacer()
            statItem(value: "\(uniqueTimezones)", label: "zones")
            Spacer()
            statItem(value: "\(awakeCount)/\(store.cities.count)", label: "awake")
            if !timeSpan.isEmpty {
                Spacer()
                statItem(value: timeSpan, label: "coverage")
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
    }

    private func statItem(value: String, label: String) -> some View {
        VStack(spacing: 1) {
            Text(value)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundColor(.secondary)
            Text(label)
                .font(.system(size: 8, weight: .regular, design: .rounded))
                .foregroundColor(.secondary.opacity(0.5))
        }
    }
}
