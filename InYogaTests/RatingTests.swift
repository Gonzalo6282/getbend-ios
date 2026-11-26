import SliceRating
import XCTest
@testable import InYoga

final class RatingTests: XCTestCase {
    /// Asks after the 2nd finished workout, then after the 10th (60+ days later).
    func testSchedule() {
        let suite = "RatingTests"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let prompt = RatingPrompt(steps: Rating.prompt.steps, keyPrefix: "t", defaults: defaults, version: "1.1")
        let start = Date(timeIntervalSince1970: 1_800_000_000)

        XCTAssertFalse(prompt.record(.workoutDone, now: start), "Not after the 1st")
        XCTAssertTrue(prompt.record(.workoutDone, now: start), "Asks after the 2nd")
        for _ in 3...10 { XCTAssertFalse(prompt.record(.workoutDone, now: start.addingTimeInterval(86_400 * 70))) }
        // Same app version: never twice. A new version on the 11th, 70 days later, may ask.
        let next = RatingPrompt(steps: Rating.prompt.steps, keyPrefix: "t", defaults: defaults, version: "1.2")
        XCTAssertTrue(next.record(.workoutDone, now: start.addingTimeInterval(86_400 * 70)))
    }
}
