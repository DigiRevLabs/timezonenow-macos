import Foundation

public struct WorldCity: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let name: String
    public let region: String
    public let timeZoneID: String

    public init(id: String, name: String, region: String, timeZoneID: String) {
        self.id = id
        self.name = name
        self.region = region
        self.timeZoneID = timeZoneID
    }

    public var timeZone: TimeZone {
        TimeZone(identifier: timeZoneID) ?? .gmt
    }

    public static let catalog: [WorldCity] = [
        WorldCity(id: "san-francisco", name: "San Francisco", region: "USA", timeZoneID: "America/Los_Angeles"),
        WorldCity(id: "new-york", name: "New York", region: "USA", timeZoneID: "America/New_York"),
        WorldCity(id: "toronto", name: "Toronto", region: "Canada", timeZoneID: "America/Toronto"),
        WorldCity(id: "chicago", name: "Chicago", region: "USA", timeZoneID: "America/Chicago"),
        WorldCity(id: "mexico-city", name: "Mexico City", region: "Mexico", timeZoneID: "America/Mexico_City"),
        WorldCity(id: "sao-paulo", name: "São Paulo", region: "Brazil", timeZoneID: "America/Sao_Paulo"),
        WorldCity(id: "london", name: "London", region: "UK", timeZoneID: "Europe/London"),
        WorldCity(id: "paris", name: "Paris", region: "France", timeZoneID: "Europe/Paris"),
        WorldCity(id: "berlin", name: "Berlin", region: "Germany", timeZoneID: "Europe/Berlin"),
        WorldCity(id: "amsterdam", name: "Amsterdam", region: "Netherlands", timeZoneID: "Europe/Amsterdam"),
        WorldCity(id: "zurich", name: "Zurich", region: "Switzerland", timeZoneID: "Europe/Zurich"),
        WorldCity(id: "istanbul", name: "Istanbul", region: "Turkey", timeZoneID: "Europe/Istanbul"),
        WorldCity(id: "dubai", name: "Dubai", region: "UAE", timeZoneID: "Asia/Dubai"),
        WorldCity(id: "mumbai", name: "Mumbai", region: "India", timeZoneID: "Asia/Kolkata"),
        WorldCity(id: "bengaluru", name: "Bengaluru", region: "India", timeZoneID: "Asia/Kolkata"),
        WorldCity(id: "singapore", name: "Singapore", region: "Singapore", timeZoneID: "Asia/Singapore"),
        WorldCity(id: "hong-kong", name: "Hong Kong", region: "China", timeZoneID: "Asia/Hong_Kong"),
        WorldCity(id: "taipei", name: "Taipei", region: "Taiwan", timeZoneID: "Asia/Taipei"),
        WorldCity(id: "tokyo", name: "Tokyo", region: "Japan", timeZoneID: "Asia/Tokyo"),
        WorldCity(id: "seoul", name: "Seoul", region: "South Korea", timeZoneID: "Asia/Seoul"),
        WorldCity(id: "sydney", name: "Sydney", region: "Australia", timeZoneID: "Australia/Sydney"),
        WorldCity(id: "auckland", name: "Auckland", region: "New Zealand", timeZoneID: "Pacific/Auckland")
    ]

    public static let defaultPinnedIDs: [String] = [
        "san-francisco",
        "new-york",
        "london",
        "mumbai",
        "tokyo"
    ]
}

public struct CityTimeSnapshot: Identifiable, Equatable, Sendable {
    public let city: WorldCity
    public let formattedTime: String
    public let abbreviation: String
    public let utcOffsetLabel: String
    public let dayDeltaLabel: String
    public let hour24: Int
    public let isWorkingHours: Bool
    public let isDaytime: Bool

    public var id: String { city.id }

    public var copyLine: String {
        "\(city.name): \(formattedTime) \(abbreviation) (\(utcOffsetLabel))"
    }
}

