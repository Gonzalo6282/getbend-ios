import XCTest
@testable import InYoga

final class SessionLogTests: XCTestCase {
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

    func testStreakStillCountsTheDayAfter() {
        _ = store.recordWorkout(minutes: 5, on: start)
        _ = store.recordWorkout(minutes: 5, on: start.addingTimeInterval(day))
        XCTAssertEqual(store.snapshot(on: start.addingTimeInterval(2 * day)).streak, 2)
        XCTAssertEqual(store.snapshot(on: start.addingTimeInterval(3 * day)).streak, 0)
        XCTAssertEqual(store.snapshot(on: start.addingTimeInterval(3 * day)).bestStreak, 2)
    }

    func testWatchSessionsAreAddedOnce() {
        let session = Session(date: start, name: "Cat cow", seconds: 45, kind: .stretch, source: .watch)
        XCTAssertEqual(store.add([session]), 1)
        XCTAssertEqual(store.add([session]), 0)
        XCTAssertEqual(store.sessions.count, 1)
    }

    func testSessionTravelsToThePhoneUnchanged() {
        let session = Session(date: start, name: "Pigeon", seconds: 55, kind: .stretch, source: .watch, level: "Beginner")
        XCTAssertEqual(Session(dictionary: session.dictionary), session)
    }

    func testImportsTheOldRecordsOnce() {
        let old = [(date: "14 March 26", name: "Morning flow", duration: "12 min", level: Optional("Beginner")),
                   (date: "15 March 26", name: "Cat cow", duration: "45 sec", level: nil)]
        store.importLegacy(old)
        store.importLegacy(old)
        let sessions = store.sessions
        XCTAssertEqual(sessions.count, 2)
        XCTAssertEqual(sessions.first?.kind, .workout)
        XCTAssertEqual(sessions.first?.seconds, 720)
        XCTAssertEqual(sessions.last?.kind, .stretch)
        XCTAssertEqual(store.snapshot(on: sessions.last!.date).minutes, 12 + 1)
    }
}
