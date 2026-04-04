import SwiftUI

struct SearchBarView: View {
    @ObservedObject var store: TimezoneStore
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)

                TextField("Add a city...", text: $store.searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, design: .rounded))
                    .focused($isFocused)

                if !store.searchText.isEmpty {
                    Button(action: { store.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary.opacity(0.3))
                    }
                    .buttonStyle(.plain)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.primary.opacity(0.04))
            )
            .animation(.easeInOut(duration: 0.15), value: isFocused)

            // Results
            if !store.searchResults.isEmpty {
                VStack(spacing: 0) {
                    ForEach(store.searchResults) { city in
                        Button(action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                store.addCity(city)
                            }
                        }) {
                            HStack(spacing: 12) {
                                Text(city.flagEmoji)
                                    .font(.system(size: 16))

                                VStack(alignment: .leading, spacing: 1) {
                                    Text(city.name)
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(.primary)
                                    Text("\(city.country) \u{00B7} \(city.abbreviation)")
                                        .font(.system(size: 10, design: .rounded))
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                Text(city.formattedTime())
                                    .font(.system(size: 14, weight: .ultraLight, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundColor(.secondary)

                                Image(systemName: "plus")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.accentColor.opacity(0.5))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color.clear)
                            )
                        }
                        .buttonStyle(SearchResultButtonStyle())
                    }
                }
                .padding(.top, 6)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: store.searchResults.count)
    }
}

struct SearchResultButtonStyle: ButtonStyle {
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(configuration.isPressed ? Color.primary.opacity(0.06) : Color.clear)
            )
            .onHover { isHovered = $0 }
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isHovered ? Color.primary.opacity(0.03) : Color.clear)
            )
    }
}
