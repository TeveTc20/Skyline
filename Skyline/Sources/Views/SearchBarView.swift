import SwiftUI

struct SearchBarView: View {
    @ObservedObject var store: TimezoneStore
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Search field
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)

                TextField("Search cities...", text: $store.searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, design: .rounded))
                    .focused($isFocused)

                if !store.searchText.isEmpty {
                    Button(action: { store.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.primary.opacity(0.04))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(
                        isFocused ? Color.accentColor.opacity(0.3) : Color.primary.opacity(0.06),
                        lineWidth: isFocused ? 1 : 0.5
                    )
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)

            // Search results
            if !store.searchResults.isEmpty {
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(store.searchResults) { city in
                            SearchResultRow(city: city) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    store.addCity(city)
                                }
                            }
                        }
                    }
                }
                .frame(maxHeight: 200)
                .padding(.top, 6)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: store.searchResults.count)
    }
}

struct SearchResultRow: View {
    let city: CityTimezone
    let onAdd: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: onAdd) {
            HStack(spacing: 10) {
                Text(city.flagEmoji)
                    .font(.system(size: 16))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 5) {
                        Text(city.name)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.primary)

                        Text(city.abbreviation)
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(
                                Capsule()
                                    .fill(Color.primary.opacity(0.06))
                            )
                    }

                    HStack(spacing: 4) {
                        Text(city.country)
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)

                        if !city.isLocalTimezone {
                            Text(city.differenceFromLocal())
                                .font(.system(size: 9, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary.opacity(0.6))
                        }
                    }
                }

                Spacer()

                Text(city.formattedTime())
                    .font(.system(size: 13, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(.secondary)

                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.accentColor.opacity(isHovered ? 0.9 : 0.5))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isHovered ? Color.primary.opacity(0.06) : Color.primary.opacity(0.02))
            )
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
