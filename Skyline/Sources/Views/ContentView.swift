import SwiftUI
import AppKit

struct PopoverContentView: View {
    @ObservedObject var store: TimezoneStore
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ContentView(store: store)
            .background(
                ZStack {
                    VisualEffectBackground()
                    LinearGradient(
                        colors: colorScheme == .dark
                            ? [
                                Color(red: 0.08, green: 0.06, blue: 0.14).opacity(0.7),
                                Color(red: 0.05, green: 0.07, blue: 0.15).opacity(0.5),
                                Color(red: 0.06, green: 0.04, blue: 0.12).opacity(0.6)
                              ]
                            : [
                                Color(red: 0.95, green: 0.94, blue: 0.98).opacity(0.6),
                                Color(red: 0.93, green: 0.95, blue: 1.0).opacity(0.4),
                                Color(red: 0.94, green: 0.93, blue: 0.97).opacity(0.5)
                              ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            )
    }
}

struct VisualEffectBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = .behindWindow
        view.material = .hudWindow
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
            // ── Header bar ──
            headerBar

            // ── Local time hero ──
            LocalTimeHeaderView(store: store)
                .padding(.horizontal, 14)
                .padding(.bottom, 8)

            Divider().opacity(0.4).padding(.horizontal, 14)

            // ── Search bar ──
            SearchBarView(store: store)
                .padding(.horizontal, 14)
                .padding(.top, 8)
                .padding(.bottom, 4)

            // ── City list ──
            cityListSection

            // ── Time Converter ──
            if store.searchText.isEmpty && !store.cities.isEmpty {
                TimeConverterView(store: store)
                    .padding(.bottom, 2)
            }

            Divider().opacity(0.4).padding(.horizontal, 14)

            // ── Time Travel Slider ──
            TimeTravelSlider(store: store)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)

            // ── Support ──
            Button(action: {
                if let url = URL(string: "https://www.paypal.com/donate/?hosted_button_id=DMT73NQXDQ882") {
                    NSWorkspace.shared.open(url)
                }
            }) {
                HStack(spacing: 5) {
                    Text("\u{2615}")
                        .font(.system(size: 11))
                    Text("Support the Creator")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                }
                .foregroundColor(.secondary.opacity(0.35))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5)
            }
            .buttonStyle(.plain)
            .onHover { h in
                if h { NSCursor.pointingHand.push() } else { NSCursor.pop() }
            }
            .padding(.bottom, 6)
        }
        .frame(width: 400)
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "globe.desk")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.linearGradient(
                    colors: [Color(red: 0.3, green: 0.5, blue: 0.95), Color(red: 0.55, green: 0.35, blue: 0.9)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))

            Text("Skyline")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(.secondary)

            Spacer()

            if !store.cities.isEmpty {
                // Compact toggle
                Button(action: { withAnimation(.spring(response: 0.3)) { store.toggleCompact() } }) {
                    Image(systemName: store.isCompact ? "rectangle.expand.vertical" : "rectangle.compress.vertical")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.4))
                        .frame(width: 24, height: 20)
                }
                .buttonStyle(.plain)
                .help(store.isCompact ? "Detailed view" : "Compact view")

                // Sort toggle
                Button(action: { store.cycleSortMode() }) {
                    HStack(spacing: 3) {
                        Image(systemName: store.sortMode.icon)
                            .font(.system(size: 9, weight: .medium))
                    }
                    .foregroundColor(.secondary.opacity(0.4))
                    .frame(width: 24, height: 20)
                }
                .buttonStyle(.plain)
                .help("Sort: \(store.sortMode.label)")

                // Share all
                Button(action: { shareAll() }) {
                    Image(systemName: showShareConfirm ? "checkmark.circle.fill" : "doc.on.doc")
                        .font(.system(size: 11))
                        .foregroundColor(showShareConfirm ? .green.opacity(0.7) : .secondary.opacity(0.35))
                        .frame(width: 24, height: 20)
                }
                .buttonStyle(.plain)
                .help("Copy all times")
            }

            Button(action: { NSApplication.shared.terminate(nil) }) {
                Image(systemName: "power.circle.fill")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary.opacity(0.25))
            }
            .buttonStyle(.plain)
            .help("Quit Skyline")
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 6)
    }

    // MARK: - City List

    @ViewBuilder
    private var cityListSection: some View {
        if !store.searchText.isEmpty && !store.searchResults.isEmpty {
            // Search results showing, hide city list
        } else if !store.searchText.isEmpty && store.searchResults.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 24, weight: .thin))
                    .foregroundColor(.secondary.opacity(0.25))
                Text("No cities found for \"\(store.searchText)\"")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary.opacity(0.4))
                Text("Try a different city or country name")
                    .font(.system(size: 10, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary.opacity(0.3))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 30)
        } else if store.cities.isEmpty {
            EmptyStateView()
                .frame(maxHeight: 200)
        } else {
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: store.isCompact ? 2 : 6) {
                    ForEach(Array(store.sortedCities.enumerated()), id: \.element.id) { index, city in
                        TimezoneRowView(
                            city: city,
                            offset: store.timeTravelOffset,
                            index: index,
                            onDelete: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    store.removeCity(city)
                                }
                            },
                            store: store
                        )
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
            }
            .frame(maxHeight: store.isCompact ? 280 : 380)
        }
    }

    private func shareAll() {
        let text = store.shareAllTimes()
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        withAnimation { showShareConfirm = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { showShareConfirm = false }
        }
    }
}

// MARK: - Empty State

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "globe.desk")
                .font(.system(size: 40, weight: .thin))
                .foregroundColor(.secondary.opacity(0.25))

            Text("No cities yet")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.secondary.opacity(0.5))

            Text("Search above to add timezones")
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundColor(.secondary.opacity(0.3))

            HStack(spacing: 4) {
                Image(systemName: "command").font(.system(size: 9))
                Image(systemName: "shift").font(.system(size: 9))
                Text("T to toggle from anywhere")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
            }
            .foregroundColor(.secondary.opacity(0.25))
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, 30)
    }
}
