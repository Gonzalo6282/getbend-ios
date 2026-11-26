import XCTest
@testable import InYoga

final class ProgressStoreTests: XCTestCase {
    var defaults: UserDefaults!
    var store: ProgressStore!
    let day: TimeInterval = 86_400
    let start = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() {
        defaults = UserDefaults(suiteName: #function)
        defaults.removePersistentDomain(forName: #function)
        store = ProgressStore(defaults: defaults)
        store.calendar = Calendar(identifier: .gregorian)
        store.calendar.timeZone = TimeZone(identifier: "UTC")!
    }

    func testFirstWorkoutStartsStreakAndEarnsBadge() {
        let s = store.recordWorkout(minutes: 8, on: start)
        XCTAssertEqual(s.sessions, 1)
        XCTAssertEqual(s.minutes, 8)
        XCTAssertEqual(s.streak, 1)
        XCTAssertEqual(s.newMilestone?.sessions, 1)
        XCTAssertEqual(s.week.last, true)
    }

    func testConsecutiveDaysGrowTheStreak() {
        _ = store.recordWorkout(minutes: 8, on: start)
        _ = store.recordWorkout(minutes: 8, on: start.addingTimeInterval(day))
        let s = store.recordWorkout(minutes: 10, on: start.addingTimeInterval(2 * day))
        XCTAssertEqual(s.streak, 3)
        XCTAssertEqual(s.newMilestone?.sessions, 3)
        XCTAssertEqual(s.week.suffix(3), [true, true, true])
    }

    func testTwoWorkoutsSameDayKeepTheStreak() {
        _ = store.recordWorkout(minutes: 8, on: start)
        let s = store.recordWorkout(minutes: 8, on: start.addingTimeInterval(3600))
        XCTAssertEqual(s.streak, 1)
        XCTAssertEqual(s.sessions, 2)
        XCTAssertNil(s.newMilestone)
    }

    func testMissedDayRestartsStreakButKeepsBest() {
        _ = store.recordWorkout(minutes: 8, on: start)
        _ = store.recordWorkout(minutes: 8, on: start.addingTimeInterval(day))
        let s = store.recordWorkout(minutes: 8, on: start.addingTimeInterval(3 * day))
        XCTAssertEqual(s.streak, 1)
        XCTAssertEqual(s.bestStreak, 2)
    }

    func testShortStretchCountsAsOneMinute() {
        XCTAssertEqual(store.recordWorkout(minutes: 0, on: start).minutes, 1)
    }
}
