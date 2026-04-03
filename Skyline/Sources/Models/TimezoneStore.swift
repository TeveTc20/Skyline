import Foundation
import Combine

enum SortMode: Int, CaseIterable {
    case custom = 0
    case name = 1
    case offset = 2

    var label: String {
        switch self {
        case .custom: return "Custom"
        case .name: return "Name"
        case .offset: return "Offset"
        }
    }

    var icon: String {
        switch self {
        case .custom: return "arrow.up.arrow.down"
        case .name: return "textformat.abc"
        case .offset: return "clock"
        }
    }
}

class TimezoneStore: ObservableObject {
    @Published var cities: [CityTimezone] = []
    @Published var timeTravelOffset: TimeInterval = 0
    @Published var searchText: String = ""
    @Published var currentDate = Date()
    @Published var isPopoverVisible = false
    @Published var sortMode: SortMode = .custom
    @Published var pinnedCityIds: Set<String> = []
    @Published var isCompact = false

    private let defaultsKey = "Skyline_SavedCities_v3"
    private let sortKey = "Skyline_SortMode"
    private let pinKey = "Skyline_PinnedCities"
    private let compactKey = "Skyline_CompactMode"

    var searchResults: [CityTimezone] {
        guard searchText.count >= 1 else { return [] }
        let query = searchText.lowercased()
        return CityDatabase.allCities
            .filter { city in
                city.name.lowercased().contains(query) ||
                city.country.lowercased().contains(query) ||
                city.abbreviation.lowercased().contains(query)
            }
            .filter { city in
                !cities.contains(where: { $0.id == city.id })
            }
            .prefix(6)
            .map { $0 }
    }

    var sortedCities: [CityTimezone] {
        let pinned = cities.filter { pinnedCityIds.contains($0.id) }
        let unpinned = cities.filter { !pinnedCityIds.contains($0.id) }

        let sortedUnpinned: [CityTimezone]
        switch sortMode {
        case .custom: sortedUnpinned = unpinned
        case .name: sortedUnpinned = unpinned.sorted { $0.name < $1.name }
        case .offset: sortedUnpinned = unpinned.sorted { $0.differenceHours() < $1.differenceHours() }
        }

        let sortedPinned: [CityTimezone]
        switch sortMode {
        case .custom: sortedPinned = pinned
        case .name: sortedPinned = pinned.sorted { $0.name < $1.name }
        case .offset: sortedPinned = pinned.sorted { $0.differenceHours() < $1.differenceHours() }
        }

        return sortedPinned + sortedUnpinned
    }

    var bestMeetingWindow: (start: Int, end: Int)? {
        guard cities.count >= 2 else { return nil }
        var bestStart = -1
        var bestEnd = -1
        var currentStart = -1

        for localHour in 0..<24 {
            let allReasonable = cities.allSatisfy { city in
                let diff = city.differenceHours()
                var cityHour = Double(localHour) + diff
                if cityHour < 0 { cityHour += 24 }
                if cityHour >= 24 { cityHour -= 24 }
                return cityHour >= 8 && cityHour < 20
            }
            if allReasonable {
                if currentStart == -1 { currentStart = localHour }
            } else {
                if currentStart != -1 {
                    let length = localHour - currentStart
                    if length > (bestEnd - bestStart) {
                        bestStart = currentStart
                        bestEnd = localHour
                    }
                    currentStart = -1
                }
            }
        }
        if currentStart != -1 {
            let length = 24 - currentStart
            if length > (bestEnd - bestStart) {
                bestStart = currentStart
                bestEnd = currentStart + length
            }
        }
        if bestStart == -1 { return nil }
        return (bestStart, bestEnd > 24 ? bestEnd - 24 : bestEnd)
    }

    init() {
        loadCities()
        sortMode = SortMode(rawValue: UserDefaults.standard.integer(forKey: sortKey)) ?? .custom
        isCompact = UserDefaults.standard.bool(forKey: compactKey)
        if let pinData = UserDefaults.standard.array(forKey: pinKey) as? [String] {
            pinnedCityIds = Set(pinData)
        }
        if cities.isEmpty {
            cities = [
                CityDatabase.allCities.first(where: { $0.name == "New York" }),
                CityDatabase.allCities.first(where: { $0.name == "London" }),
                CityDatabase.allCities.first(where: { $0.name == "Tokyo" }),
                CityDatabase.allCities.first(where: { $0.name == "Sydney" }),
            ].compactMap { $0 }
            saveCities()
        }
    }

    func tick() { currentDate = Date() }
    func onPopoverOpen() { isPopoverVisible = true }

    func cycleSortMode() {
        let next = (sortMode.rawValue + 1) % SortMode.allCases.count
        sortMode = SortMode(rawValue: next) ?? .custom
        UserDefaults.standard.set(sortMode.rawValue, forKey: sortKey)
    }

    func toggleCompact() {
        isCompact.toggle()
        UserDefaults.standard.set(isCompact, forKey: compactKey)
    }

    func togglePin(_ city: CityTimezone) {
        if pinnedCityIds.contains(city.id) {
            pinnedCityIds.remove(city.id)
        } else {
            pinnedCityIds.insert(city.id)
        }
        UserDefaults.standard.set(Array(pinnedCityIds), forKey: pinKey)
    }

    func isPinned(_ city: CityTimezone) -> Bool {
        pinnedCityIds.contains(city.id)
    }

    func addCity(_ city: CityTimezone) {
        guard !cities.contains(where: { $0.id == city.id }) else { return }
        cities.append(city)
        searchText = ""
        saveCities()
    }

    func removeCity(_ city: CityTimezone) {
        cities.removeAll { $0.id == city.id }
        pinnedCityIds.remove(city.id)
        saveCities()
    }

    func resetTimeTravel() { timeTravelOffset = 0 }

    func shareAllTimes() -> String {
        let header = "\(CityTimezone.localCityName) (\(CityTimezone.localAbbreviation)) \u{2014} \(CityTimezone.localFormattedTime(offsetBy: timeTravelOffset))"
        let divider = String(repeating: "\u{2500}", count: 36)
        let rows = sortedCities.map { city in
            let pin = pinnedCityIds.contains(city.id) ? "\u{2B50} " : ""
            return "\(pin)\(city.flagEmoji) \(city.name) (\(city.abbreviation)): \(city.formattedTime(offsetBy: timeTravelOffset))  \(city.differenceFromLocal())"
        }
        return ([header, divider] + rows + ["", "Shared via Skyline"]).joined(separator: "\n")
    }

    private func saveCities() {
        if let data = try? JSONEncoder().encode(cities) {
            UserDefaults.standard.set(data, forKey: defaultsKey)
        }
    }

    private func loadCities() {
        let keys = [defaultsKey, "OrbitTime_SavedCities_v2"]
        for key in keys {
            if let data = UserDefaults.standard.data(forKey: key),
               let saved = try? JSONDecoder().decode([CityTimezone].self, from: data),
               !saved.isEmpty {
                cities = saved
                return
            }
        }
    }
}
