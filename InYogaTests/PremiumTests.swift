import XCTest
@testable import InYoga

final class PremiumTests: XCTestCase {
    /// Free users get the first workout and the first stretch (GetBend 1.0 rule).
    func testOnlyFirstItemIsFree() {
        XCTAssertTrue(Premium.isFree(index: 0))
        XCTAssertFalse(Premium.isFree(index: 1))
        XCTAssertFalse(Premium.isFree(index: 12))
    }

    func testSameEntitlementAsVersion1() {
        XCTAssertEqual(Premium.entitlement, "fullappaccess")
    }

    /// The paywall shows monthly first, annual second.
    func testProductOrder() {
        XCTAssertEqual(Premium.productIDs, [Premium.ProductID.monthly, Premium.ProductID.annual])
    }
}
