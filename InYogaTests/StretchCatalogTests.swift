import UIKit
import XCTest
@testable import InYoga

/// The 14 stretches in Home's top row (from MyApp/Top bar).
final class StretchCatalogTests: XCTestCase {
    let stretches = Collection.fetchCollection()

    func testAllFourteenStretches() {
        XCTAssertEqual(stretches.count, 14)
        XCTAssertEqual(stretches.first?.programName, "Cat cow", "The free stretch stays first")
        XCTAssertEqual(Set(stretches.map(\.videoUrl)).count, 14, "No duplicate videos")
    }

    func testEveryStretchHasItsVideoAndImages() {
        for s in stretches {
            XCTAssertNotNil(Bundle.main.path(forResource: s.videoUrl, ofType: "mp4"), "Missing video \(s.videoUrl).mp4")
            XCTAssertNotNil(UIImage(named: s.imageName), "Missing icon \(s.imageName)")
            XCTAssertNotNil(UIImage(named: s.descriptionImage), "Missing photo \(s.descriptionImage)")
            XCTAssertFalse(s.description.isEmpty)
        }
    }

    /// The source file had the Knee hug text under Pigeon by mistake.
    func testPigeonHasItsOwnDescription() {
        let pigeon = stretches.first { $0.programName == "Pigeon" }
        XCTAssertTrue(pigeon?.description.hasPrefix("To perform the Pigeon stretch") ?? false)
    }
}
