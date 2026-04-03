import Foundation

struct CityTimezone: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let country: String
    let countryCode: String
    let timeZoneIdentifier: String

    var flagEmoji: String {
        let base: UInt32 = 127397
        return countryCode.uppercased().unicodeScalars.compactMap {
            UnicodeScalar(base + $0.value)
        }.map { String($0) }.joined()
    }

    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }

    var fullTimezoneName: String {
        timeZone.localizedName(for: .standard, locale: .current) ?? timeZoneIdentifier
    }

    var abbreviation: String {
        // Prefer the well-known abbreviation from our map, fall back to system
        if let known = Self.knownAbbreviations[timeZoneIdentifier] {
            return known
        }
        let sysAbbr = timeZone.abbreviation() ?? ""
        // If the system gave us a real abbreviation (not GMT+X), use it
        if !sysAbbr.isEmpty && !sysAbbr.hasPrefix("GMT+") && !sysAbbr.hasPrefix("GMT-") {
            return sysAbbr
        }
        return utcOffsetString()
    }

    private static let knownAbbreviations: [String: String] = [
        // Americas
        "America/New_York": "EST", "America/Chicago": "CST", "America/Denver": "MST",
        "America/Los_Angeles": "PST", "America/Phoenix": "MST", "America/Anchorage": "AKST",
        "Pacific/Honolulu": "HST", "America/Detroit": "EST",
        "America/Indiana/Indianapolis": "EST", "America/Kentucky/Louisville": "EST",
        "America/Toronto": "EST", "America/Montreal": "EST", "America/Vancouver": "PST",
        "America/Edmonton": "MST", "America/Winnipeg": "CST", "America/Halifax": "AST",
        "America/Mexico_City": "CST", "America/Monterrey": "CST", "America/Tijuana": "PST",
        "America/Chihuahua": "CST", "America/Cancun": "EST", "America/Merida": "CST",
        "America/Guatemala": "CST", "America/El_Salvador": "CST",
        "America/Tegucigalpa": "CST", "America/Managua": "CST",
        "America/Costa_Rica": "CST", "America/Panama": "EST",
        "America/Havana": "CST", "America/Santo_Domingo": "AST",
        "America/Puerto_Rico": "AST", "America/Jamaica": "EST",
        "America/Port-au-Prince": "EST",
        "America/Sao_Paulo": "BRT", "America/Bahia": "BRT",
        "America/Fortaleza": "BRT", "America/Manaus": "AMT",
        "America/Recife": "BRT", "America/Belem": "BRT",
        "America/Argentina/Buenos_Aires": "ART", "America/Argentina/Cordoba": "ART",
        "America/Argentina/Mendoza": "ART",
        "America/Santiago": "CLT", "America/Lima": "PET",
        "America/Bogota": "COT", "America/Caracas": "VET",
        "America/Guayaquil": "ECT", "America/Montevideo": "UYT",
        "America/Asuncion": "PYT", "America/La_Paz": "BOT",
        "America/Guyana": "GYT", "America/Paramaribo": "SRT",
        // Europe
        "Europe/London": "GMT", "Europe/Dublin": "GMT",
        "Europe/Paris": "CET", "Europe/Berlin": "CET", "Europe/Rome": "CET",
        "Europe/Madrid": "CET", "Europe/Amsterdam": "CET", "Europe/Brussels": "CET",
        "Europe/Vienna": "CET", "Europe/Zurich": "CET", "Europe/Stockholm": "CET",
        "Europe/Oslo": "CET", "Europe/Copenhagen": "CET", "Europe/Helsinki": "EET",
        "Europe/Warsaw": "CET", "Europe/Prague": "CET", "Europe/Budapest": "CET",
        "Europe/Bucharest": "EET", "Europe/Sofia": "EET", "Europe/Athens": "EET",
        "Europe/Istanbul": "TRT", "Europe/Moscow": "MSK",
        "Europe/Kyiv": "EET", "Europe/Lisbon": "WET",
        "Europe/Belgrade": "CET", "Europe/Zagreb": "CET",
        "Europe/Bratislava": "CET", "Europe/Ljubljana": "CET",
        "Europe/Tallinn": "EET", "Europe/Riga": "EET", "Europe/Vilnius": "EET",
        "Europe/Minsk": "MSK", "Europe/Chisinau": "EET",
        "Europe/Luxembourg": "CET", "Europe/Monaco": "CET",
        "Europe/Sarajevo": "CET", "Europe/Skopje": "CET",
        "Europe/Tirane": "CET", "Europe/Podgorica": "CET",
        "Europe/Malta": "CET", "Europe/Samara": "SAMT",
        "Europe/Volgograd": "MSK",
        "Atlantic/Reykjavik": "GMT", "Atlantic/Canary": "WET",
        // Middle East
        "Asia/Jerusalem": "IST", "Asia/Dubai": "GST", "Asia/Riyadh": "AST",
        "Asia/Qatar": "AST", "Asia/Kuwait": "AST", "Asia/Bahrain": "AST",
        "Asia/Muscat": "GST", "Asia/Tehran": "IRST", "Asia/Baghdad": "AST",
        "Asia/Amman": "EET", "Asia/Beirut": "EET", "Asia/Damascus": "EET",
        "Asia/Aden": "AST", "Asia/Nicosia": "EET",
        // Central Asia
        "Asia/Almaty": "ALMT", "Asia/Tashkent": "UZT", "Asia/Samarkand": "UZT",
        "Asia/Bishkek": "KGT", "Asia/Dushanbe": "TJT", "Asia/Ashgabat": "TMT",
        "Asia/Baku": "AZT", "Asia/Tbilisi": "GET", "Asia/Yerevan": "AMT",
        // South Asia
        "Asia/Kolkata": "IST", "Asia/Karachi": "PKT", "Asia/Dhaka": "BST",
        "Asia/Colombo": "IST", "Asia/Kathmandu": "NPT", "Asia/Kabul": "AFT",
        "Indian/Maldives": "MVT",
        // East Asia
        "Asia/Tokyo": "JST", "Asia/Seoul": "KST",
        "Asia/Shanghai": "CST", "Asia/Hong_Kong": "HKT",
        "Asia/Taipei": "CST", "Asia/Macau": "CST",
        "Asia/Ulaanbaatar": "ULAT", "Asia/Pyongyang": "KST",
        "Asia/Urumqi": "XJT",
        // Southeast Asia
        "Asia/Singapore": "SGT", "Asia/Bangkok": "ICT",
        "Asia/Jakarta": "WIB", "Asia/Makassar": "WITA",
        "Asia/Manila": "PHT", "Asia/Kuala_Lumpur": "MYT",
        "Asia/Ho_Chi_Minh": "ICT", "Asia/Yangon": "MMT",
        "Asia/Phnom_Penh": "ICT", "Asia/Vientiane": "ICT",
        "Asia/Brunei": "BNT", "Asia/Dili": "TLT",
        // Russia
        "Asia/Novosibirsk": "NOVT", "Asia/Yekaterinburg": "YEKT",
        "Asia/Krasnoyarsk": "KRAT", "Asia/Vladivostok": "VLAT",
        "Asia/Omsk": "OMST", "Asia/Irkutsk": "IRKT",
        // Oceania
        "Australia/Sydney": "AEST", "Australia/Melbourne": "AEST",
        "Australia/Brisbane": "AEST", "Australia/Perth": "AWST",
        "Australia/Adelaide": "ACST", "Australia/Hobart": "AEST",
        "Australia/Darwin": "ACST",
        "Pacific/Auckland": "NZST", "Pacific/Fiji": "FJT",
        "Pacific/Port_Moresby": "PGT", "Pacific/Noumea": "NCT",
        "Pacific/Apia": "WST", "Pacific/Tongatapu": "TOT",
        // Africa
        "Africa/Cairo": "EET", "Africa/Casablanca": "WET",
        "Africa/Algiers": "CET", "Africa/Tunis": "CET",
        "Africa/Tripoli": "EET", "Africa/Khartoum": "CAT",
        "Africa/Lagos": "WAT", "Africa/Accra": "GMT",
        "Africa/Dakar": "GMT", "Africa/Abidjan": "GMT",
        "Africa/Nairobi": "EAT", "Africa/Addis_Ababa": "EAT",
        "Africa/Dar_es_Salaam": "EAT", "Africa/Kampala": "EAT",
        "Africa/Kigali": "CAT", "Africa/Mogadishu": "EAT",
        "Africa/Johannesburg": "SAST", "Africa/Maputo": "CAT",
        "Africa/Lusaka": "CAT", "Africa/Harare": "CAT",
        "Africa/Windhoek": "CAT", "Africa/Gaborone": "CAT",
        "Africa/Blantyre": "CAT", "Africa/Luanda": "WAT",
        "Africa/Kinshasa": "WAT", "Africa/Lubumbashi": "CAT",
        "Africa/Douala": "WAT", "Africa/Libreville": "WAT",
        "Africa/Bangui": "WAT", "Africa/Ndjamena": "WAT",
        "Africa/Brazzaville": "WAT",
        "Africa/Bamako": "GMT", "Africa/Ouagadougou": "GMT",
        "Africa/Conakry": "GMT", "Africa/Lome": "GMT",
        "Africa/Porto-Novo": "WAT", "Africa/Niamey": "WAT",
        "Africa/Nouakchott": "GMT", "Africa/Freetown": "GMT",
        "Africa/Monrovia": "GMT", "Africa/Bujumbura": "CAT",
        "Africa/Djibouti": "EAT", "Africa/Asmara": "EAT",
        "Indian/Antananarivo": "EAT", "Indian/Mauritius": "MUT",
    ]

    var isLocalTimezone: Bool {
        timeZone.secondsFromGMT() == TimeZone.current.secondsFromGMT()
    }

    var isDST: Bool {
        timeZone.isDaylightSavingTime()
    }

    func formattedTime(offsetBy seconds: TimeInterval = 0) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: Date().addingTimeInterval(seconds))
    }

    func formattedDate(offsetBy seconds: TimeInterval = 0) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: Date().addingTimeInterval(seconds))
    }

    func hourFloat(offsetBy seconds: TimeInterval = 0) -> Double {
        var cal = Calendar.current
        cal.timeZone = timeZone
        let date = Date().addingTimeInterval(seconds)
        let hour = cal.component(.hour, from: date)
        let minute = cal.component(.minute, from: date)
        return Double(hour) + Double(minute) / 60.0
    }

    func minuteOfDay(offsetBy seconds: TimeInterval = 0) -> Double {
        var cal = Calendar.current
        cal.timeZone = timeZone
        let date = Date().addingTimeInterval(seconds)
        let hour = cal.component(.hour, from: date)
        let minute = cal.component(.minute, from: date)
        return Double(hour * 60 + minute)
    }

    func utcOffsetString() -> String {
        let seconds = timeZone.secondsFromGMT()
        let hours = seconds / 3600
        let minutes = abs(seconds % 3600) / 60
        if minutes == 0 {
            return String(format: "UTC%+d", hours)
        }
        return String(format: "UTC%+d:%02d", hours, minutes)
    }

    func differenceFromLocal() -> String {
        let localOffset = TimeZone.current.secondsFromGMT()
        let cityOffset = timeZone.secondsFromGMT()
        let diff = cityOffset - localOffset
        if diff == 0 { return "Same time" }
        let sign = diff > 0 ? "+" : "-"
        let absDiff = abs(diff)
        let hours = absDiff / 3600
        let minutes = (absDiff % 3600) / 60
        if minutes == 0 {
            return "\(sign)\(hours)HRS"
        }
        return "\(sign)\(hours)H \(minutes)M"
    }

    func differenceHours() -> Double {
        let localOffset = TimeZone.current.secondsFromGMT()
        let cityOffset = timeZone.secondsFromGMT()
        return Double(cityOffset - localOffset) / 3600.0
    }

    func dayDifference(offsetBy seconds: TimeInterval = 0) -> String? {
        var localCal = Calendar.current
        localCal.timeZone = .current
        var cityCal = Calendar.current
        cityCal.timeZone = timeZone
        let now = Date().addingTimeInterval(seconds)
        let localDayNum = localCal.ordinality(of: .day, in: .era, for: now) ?? 0
        let cityDayNum = cityCal.ordinality(of: .day, in: .era, for: now) ?? 0
        let diff = cityDayNum - localDayNum
        if diff == 1 { return "Tomorrow" }
        if diff == -1 { return "Yesterday" }
        if diff != 0 { return "\(diff > 0 ? "+" : "")\(diff)d" }
        return nil
    }

    /// Availability status for the city
    enum Availability: String {
        case available = "Available"       // 9-17
        case fringe = "Early/Late"         // 7-9, 17-20
        case sleeping = "Off hours"        // 20-7
    }

    func availability(offsetBy seconds: TimeInterval = 0) -> Availability {
        let h = hourFloat(offsetBy: seconds)
        if h >= 9 && h < 17 { return .available }
        if (h >= 7 && h < 9) || (h >= 17 && h < 20) { return .fringe }
        return .sleeping
    }

    /// Contextual greeting
    func greeting(offsetBy seconds: TimeInterval = 0) -> String {
        let h = hourFloat(offsetBy: seconds)
        switch h {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default: return "Good night"
        }
    }

    // MARK: - Local helpers

    static var localAbbreviation: String {
        TimeZone.current.abbreviation() ?? "Local"
    }

    static var localCityName: String {
        let id = TimeZone.current.identifier
        let parts = id.split(separator: "/")
        let city = parts.last.map(String.init) ?? id
        return city.replacingOccurrences(of: "_", with: " ")
    }

    static func localFormattedTime(offsetBy seconds: TimeInterval = 0) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = .current
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: Date().addingTimeInterval(seconds))
    }

    static func localFormattedSeconds() -> String {
        let formatter = DateFormatter()
        formatter.timeZone = .current
        formatter.dateFormat = "ss"
        return formatter.string(from: Date())
    }

    static func localFormattedDate(offsetBy seconds: TimeInterval = 0) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = .current
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: Date().addingTimeInterval(seconds))
    }

    static var localMinuteOfDay: Double {
        var cal = Calendar.current
        cal.timeZone = .current
        let hour = cal.component(.hour, from: Date())
        let minute = cal.component(.minute, from: Date())
        return Double(hour * 60 + minute)
    }
}
