import Foundation

/// Which picture each screen shows: Micah Walters' pictures, or the originals.
///
/// The original pictures stay in the app (Assets) and on the server. This file
/// swaps each one for Micah's version.
///
/// TO GO BACK TO THE ORIGINAL PICTURES: in each entry below, comment out the active
/// line and uncomment the line above it (`// "cat-cow-photo",`). Never leave both active.
enum AppImages {

    /// Pictures inside the app (Assets.xcassets). Key = the original asset name.
    static let assets: [String: String] = [
        // Stretch photos on the description screen (Menu Images › Stretch Images)
        "cat-cow-photo":
            // "cat-cow-photo",
            "micah-cat-cow-photo",
        "child-pose-photo":
            // "child-pose-photo",
            "micah-child-pose-photo",
        "thread-needle-photo":
            // "thread-needle-photo",
            "micah-thread-needle-photo",
        "cobra-pose-photo":
            // "cobra-pose-photo",
            "micah-cobra-photo",
        "alternate-lats-photo":
            // "alternate-lats-photo",
            "micah-alternate-lats-photo",
        "hamstring-stretch-photo":
            // "hamstring-stretch-photo",
            "micah-hamstring-photo",
        "walk-dog-photo":
            // "walk-dog-photo",
            "micah-walk-dog-photo",
        "torso-rotation-photo":
            // "torso-rotation-photo",
            "micah-torso-rotation-photo",
        "piriformis-stretch-photo":
            // "piriformis-stretch-photo",
            "micah-piriformis-photo",
        "neck-stretch-photo":
            // "neck-stretch-photo",
            "micah-neck-photo",
        "baby-pose-photo":
            // "baby-pose-photo",
            "micah-happy-baby-photo",
        "knee-hug-photo":
            // "knee-hug-photo",
            "micah-knee-hug-photo",
        "sleeping-pigeon-photo":
            // "sleeping-pigeon-photo",
            "micah-sleeping-pigeon-photo",
        "pigeon-pose-photo":
            // "pigeon-pose-photo",
            "micah-pigeon-photo",

        // Onboarding (Onboarding Images)
        "onboarding-one-image":
            // "onboarding-one-image",
            "micah-onboarding-one-image",
        "onboarding-two-image":
            // "onboarding-two-image",
            "micah-onboarding-two-image",
        "onboarding-three-image":
            // "onboarding-three-image",
            "micah-onboarding-three-image",

        // Paywall (Subscription Images)
        "premium-image":
            // "premium-image",
            "micah-premium-image",
        "premium-two-image":
            // "premium-two-image",
            "micah-premium-two-image",
        "premium-three-image":
            // "premium-three-image",
            "micah-premium-three-image",

        // Splash (General Image)
        "splash-image":
            // "splash-image",
            "micah-splash-image",
    ]

    /// Workout pictures from yoga.json (its imageUrl), on https://vpn.getbend.co.uk/<folder>/.
    /// Key = the imageUrl in yoga.json; value = the picture that shows.
    static let workouts: [String: String] = [
        "https://vpn.getbend.co.uk/8-lower/lower.png":
            // "https://vpn.getbend.co.uk/8-lower/lower.png",
            "https://vpn.getbend.co.uk/8-lower/micah-lower-body-8min.png",
        "https://vpn.getbend.co.uk/8-upper/upper.png":
            // "https://vpn.getbend.co.uk/8-upper/upper.png",
            "https://vpn.getbend.co.uk/8-upper/micah-fix-shoulders-8min.png",
        "https://vpn.getbend.co.uk/8-upper-daily/upper-daily.png":
            // "https://vpn.getbend.co.uk/8-upper-daily/upper-daily.png",
            "https://vpn.getbend.co.uk/8-upper-daily/micah-good-posture-8min.png",
        "https://vpn.getbend.co.uk/10-full/full.png":
            // "https://vpn.getbend.co.uk/10-full/full.png",
            "https://vpn.getbend.co.uk/10-full/micah-full-body-standing-10min.png",
        "https://vpn.getbend.co.uk/10-lower/lower-body.png":
            // "https://vpn.getbend.co.uk/10-lower/lower-body.png",
            "https://vpn.getbend.co.uk/10-lower/micah-lower-body-10min.png",
        "https://vpn.getbend.co.uk/10-standing/standing.png":
            // "https://vpn.getbend.co.uk/10-standing/standing.png",
            "https://vpn.getbend.co.uk/10-standing/micah-perfect-standing-10min.png",
        "https://vpn.getbend.co.uk/10-standing-full/standing-full.png":
            // "https://vpn.getbend.co.uk/10-standing-full/standing-full.png",
            "https://vpn.getbend.co.uk/10-standing-full/micah-standing-full-body-10min.png",
        "https://vpn.getbend.co.uk/12-daily/daily-morning.png":
            // "https://vpn.getbend.co.uk/12-daily/daily-morning.png",
            "https://vpn.getbend.co.uk/12-daily/micah-daily-morning-12min.png",
        "https://vpn.getbend.co.uk/14-stretching/full-body.png":
            // "https://vpn.getbend.co.uk/14-stretching/full-body.png",
            "https://vpn.getbend.co.uk/14-stretching/micah-after-workout-14min.png",
        "https://vpn.getbend.co.uk/20-hip/hip-alignment.png":
            // "https://vpn.getbend.co.uk/20-hip/hip-alignment.png",
            "https://vpn.getbend.co.uk/20-hip/micah-hip-alignment-20min.png",
        "https://vpn.getbend.co.uk/20-splits/splits.png":
            // "https://vpn.getbend.co.uk/20-splits/splits.png",
            "https://vpn.getbend.co.uk/20-splits/micah-splits-20min.png",
        "https://vpn.getbend.co.uk/daily-routine/daily-routine.png":
            // "https://vpn.getbend.co.uk/daily-routine/daily-routine.png",
            "https://vpn.getbend.co.uk/daily-routine/micah-warm-up-8min.png",
        "https://vpn.getbend.co.uk/fix-forward-posture/fix-posture.png":
            // "https://vpn.getbend.co.uk/fix-forward-posture/fix-posture.png",
            "https://vpn.getbend.co.uk/fix-forward-posture/micah-forward-head-10min.png",
        "https://vpn.getbend.co.uk/back-neck-pain/neck-pain.png":
            // "https://vpn.getbend.co.uk/back-neck-pain/neck-pain.png",
            "https://vpn.getbend.co.uk/back-neck-pain/micah-back-neck-pain-8min.png",
        "https://vpn.getbend.co.uk/morning-stretch/morning-stretch.png":
            // "https://vpn.getbend.co.uk/morning-stretch/morning-stretch.png",
            "https://vpn.getbend.co.uk/morning-stretch/micah-wake-up-12min.png",
        "https://vpn.getbend.co.uk/period-pain/period-pain.png":
            // "https://vpn.getbend.co.uk/period-pain/period-pain.png",
            "https://vpn.getbend.co.uk/period-pain/micah-period-pain-15min.png",
        "https://vpn.getbend.co.uk/seated-full/seated-full.png":
            // "https://vpn.getbend.co.uk/seated-full/seated-full.png",
            "https://vpn.getbend.co.uk/seated-full/micah-seated-10min.png",
    ]

    /// The asset to show for an original asset name.
    static func asset(_ name: String) -> String { assets[name] ?? name }

    /// The picture to show for a workout imageUrl from yoga.json.
    static func workout(_ url: String) -> String { workouts[url] ?? url }
}
