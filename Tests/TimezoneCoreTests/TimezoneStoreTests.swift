import Foundation
import Testing
@testable import TimezoneCore

@MainActor
struct TimezoneStoreTests {
    private func makeDefaults() -> UserDefaults {
        let suite = "com.digirevlabs.timezonenow.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @Test func loadsDefaultPinnedCities() {
        let fixedDate = Date(timeIntervalSince1970: 1_700_000_000)
        let store = TimezoneStore(defaults: makeDefaults(), clock: { fixedDate }, startTicker: false)
        #expect(store.pinnedCities.count == 5)
        #expect(store.isScrubbing == false)
        #expect(store.scrubOffsetLabel == "Live")
    }

    @Test func scrubOffsetShiftsReferenceDate() {
        let fixedDate = Date(timeIntervalSince1970: 1_700_000_000)
        let store = TimezoneStore(defaults: makeDefaults(), clock: { fixedDate }, startTicker: false)
        store.scrubMinutes = 90
        #expect(store.isScrubbing == true)
        #expect(store.scrubOffsetLabel == "+1h 30m")
        #expect(store.referenceDate == fixedDate.addingTimeInterval(90 * 60))

        store.resetToNow()
        #expect(store.isScrubbing == false)
    }

    @Test func addAndRemoveCityPersists() {
        let defaults = makeDefaults()
        let store = TimezoneStore(defaults: defaults, startTicker: false)
        let sydney = WorldCity.catalog.first { $0.id == "sydney" }!
        store.addCity(sydney)
        #expect(store.pinnedCities.contains(sydney))

        store.removeCity(sydney)
        #expect(!store.pinnedCities.contains(sydney))
    }
}

