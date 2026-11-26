import Foundation
import RevenueCat
import SlicePurchases

/// GetBend's purchase settings and the one place the app asks "is this user Premium?".
///
/// Premium comes from SlicePurchases: RevenueCat's `fullappaccess`
/// entitlement OR Apple's own verified transactions, so a purchase unlocks
/// even when RevenueCat is slow.
enum Premium {
    /// RevenueCat entitlement (same as GetBend 1.0).
    static let entitlement = "fullappaccess"

    /// App Store product IDs, in paywall order: monthly first, annual second
    /// (the paywall's two cards).
    static let productIDs = [ProductID.monthly, ProductID.annual]

    enum ProductID {
        static let monthly = "getbend.montlhy.999"  // spelling as created in App Store Connect
        static let annual = "getbend.annual.3499"
    }

    /// Call once at launch.
    @MainActor
    static func configure() {
        PurchaseManager.shared.configure(PurchaseConfig(
            // Run from Xcode with GetBend.storekit: StoreKit 2 directly, no RevenueCat.
            revenueCatAPIKey: isStoreKitTesting ? nil : revenueCatApiKey,
            entitlement: entitlement,
            productIDs: productIDs,
            forcePremium: ProcessInfo.processInfo.arguments.contains("-premium")
        ))
    }

    /// True when Xcode runs the app with GetBend.storekit (the scheme's launch argument).
    static var isStoreKitTesting: Bool {
        ProcessInfo.processInfo.arguments.contains("-storekitTesting")
    }

    /// Calls `completion` on the main thread with the user's Premium status.
    /// Checks the cached state first, then RevenueCat and Apple's records.
    static func check(_ completion: @escaping (Bool) -> Void) {
        Task { @MainActor in
            completion(await isActive())
        }
    }

    @MainActor
    static func isActive() async -> Bool {
        let manager = PurchaseManager.shared
        if manager.isPremium { return true }
        await manager.refreshStoreKitEntitlement()
        if manager.isPremium { return true }
        guard manager.usesRevenueCat,
              let info = try? await Purchases.shared.customerInfo() else { return false }
        return info.entitlements.active[entitlement] != nil
    }

    /// Free users can open the first workout and the first stretch only (GetBend 1.0 rule).
    static func isFree(index: Int) -> Bool { index == 0 }
}
