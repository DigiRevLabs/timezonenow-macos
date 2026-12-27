import Combine
import Foundation

@MainActor
public final class TimezoneStore: ObservableObject {
    @Published public private(set) var pinnedCities: [WorldCity]
    @Published public private(set) var now: Date
    @Published public var scrubMinutes: Double = 0
    @Published public var use24HourFormat: Bool {
        didSet { defaults.set(use24HourFormat, forKey: Keys.use24Hour) }
    }

    private let defaults: UserDefaults
    private let clock: () -> Date
    private var tickerTask: Task<Void, Never>?

    private enum Keys {
        static let pinnedIDs = "timezonenow.pinnedIDs"
        static let use24Hour = "timezonenow.use24Hour"
    }

    public init(
        defaults: UserDefaults = .standard,
        clock: @escaping () -> Date = Date.init,
        startTicker: Bool = true
    ) {
        self.defaults = defaults
        self.clock = clock
        self.now = clock()
        self.use24HourFormat = defaults.bool(forKey: Keys.use24Hour)

        let savedIDs = defaults.stringArray(forKey: Keys.pinnedIDs) ?? WorldCity.defaultPinnedIDs
        let byID = Dictionary(uniqueKeysWithValues: WorldCity.catalog.map { ($0.id, $0) })
        let resolved = savedIDs.compactMap { byID[$0] }
        self.pinnedCities = resolved.isEmpty
            ? WorldCity.defaultPinnedIDs.compactMap { byID[$0] }
            : resolved

        if startTicker {
            beginTicking()
        }
    }

    public var referenceDate: Date {
        now.addingTimeInterval(scrubMinutes * 60)
    }

    public var isScrubbing: Bool {
        abs(scrubMinutes) >= 1
    }

    public var scrubOffsetLabel: String {
        let totalMinutes = Int(scrubMinutes.rounded())
        if totalMinutes == 0 { return "Live" }
        let sign = totalMinutes > 0 ? "+" : "-"
        let absMin = abs(totalMinutes)
        let hours = absMin / 60
        let mins = absMin % 60
        if mins == 0 {
            return "\(sign)\(hours)h"
        }
        return "\(sign)\(hours)h \(mins)m"
    }

    public var snapshots: [CityTimeSnapshot] {
        pinnedCities.map { snapshot(for: $0, at: referenceDate) }
    }

    public var availableCitiesToAdd: [WorldCity] {
        let pinnedSet = Set(pinnedCities.map(\.id))
        return WorldCity.catalog.filter { !pinnedSet.contains($0.id) }
    }

    public func resetToNow() {
        scrubMinutes = 0
        now = clock()
    }

    public func addCity(_ city: WorldCity) {
        guard !pinnedCities.contains(where: { $0.id == city.id }) else { return }
        pinnedCities.append(city)
        savePinnedCities()
    }

    public func removeCity(_ city: WorldCity) {
        guard pinnedCities.count > 1 else { return }
        pinnedCities.removeAll { $0.id == city.id }
        savePinnedCities()
    }

    public func formattedSummaryForClipboard() -> String {
        snapshots.map(\.copyLine).joined(separator: "\n")
    }

    public func snapshot(
        for city: WorldCity,
        at date: Date,
        localTimeZone: TimeZone = .current
    ) -> CityTimeSnapshot {
        let tz = city.timeZone

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = tz
        formatter.dateFormat = use24HourFormat ? "HH:mm" : "h:mm a"
        let formattedTime = formatter.string(from: date)

        var targetCal = Calendar(identifier: .gregorian)
        targetCal.timeZone = tz
        let hour24 = targetCal.component(.hour, from: date)

        var localCal = Calendar(identifier: .gregorian)
        localCal.timeZone = localTimeZone
        let localDayStart = localCal.startOfDay(for: date)
        let targetComponents = targetCal.dateComponents([.year, .month, .day], from: date)
        let localComponents = localCal.dateComponents([.year, .month, .day], from: localDayStart)

        let dayDeltaLabel: String
        if let localDateOnly = localCal.date(from: localComponents),
           let targetDateOnly = localCal.date(from: targetComponents),
           let diffDays = localCal.dateComponents([.day], from: localDateOnly, to: targetDateOnly).day {
            if diffDays > 0 {
                dayDeltaLabel = "+\(diffDays)d"
            } else if diffDays < 0 {
                dayDeltaLabel = "\(diffDays)d"
            } else {
                dayDeltaLabel = "Today"
            }
        } else {
            dayDeltaLabel = "Today"
        }

        let offsetSec = tz.secondsFromGMT(for: date)
        let sign = offsetSec >= 0 ? "+" : "-"
        let absSec = abs(offsetSec)
        let offHours = absSec / 3600
        let offMins = (absSec % 3600) / 60
        let utcOffsetLabel = offMins == 0
            ? "UTC\(sign)\(offHours)"
            : String(format: "UTC%@%d:%02d", sign, offHours, offMins)

        let abbr = tz.abbreviation(for: date) ?? utcOffsetLabel
        let isWorkingHours = (9..<18).contains(hour24)
        let isDaytime = (6..<19).contains(hour24)

        return CityTimeSnapshot(
            city: city,
            formattedTime: formattedTime,
            abbreviation: abbr,
            utcOffsetLabel: utcOffsetLabel,
            dayDeltaLabel: dayDeltaLabel,
            hour24: hour24,
            isWorkingHours: isWorkingHours,
            isDaytime: isDaytime
        )
    }

    private func savePinnedCities() {
        defaults.set(pinnedCities.map(\.id), forKey: Keys.pinnedIDs)
    }

    private func beginTicking() {
        tickerTask?.cancel()
        tickerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { break }
                if let self, !self.isScrubbing {
                    self.now = self.clock()
                }
            }
        }
    }
}

