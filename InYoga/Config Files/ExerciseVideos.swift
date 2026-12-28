import Foundation

/// Which video each exercise and workout plays.
///
/// The app's content still names the original videos (`Collection.swift` for the
/// stretches, `yoga.json` on the server for the workouts). This file swaps each one
/// for Micah Walters' version. The original videos stay in the app and on the server.
///
/// TO GO BACK TO THE ORIGINAL VIDEOS: in each entry below, comment out the active
/// line and uncomment the line above it (`// "cat-cow",`). Never leave both active.
enum ExerciseVideos {

    /// Short clips at the top of Home, bundled in Menu Controller/Model/Offline Exercises.
    /// Key = the name in Collection.swift; value = the file that plays (without .mp4).
    static let clips: [String: String] = [
        "cat-cow":
            // "cat-cow",
            "micah-cat-cow",
        "child-pose":
            // "child-pose",
            "micah-child-pose",
        "thread-needle":
            // "thread-needle",
            "micah-thread-needle",
        "cobra-pose":
            // "cobra-pose",
            "micah-cobra",
        "alternate-lats":
            // "alternate-lats",
            "micah-alternate-lats",
        "hamstring-stretch":
            // "hamstring-stretch",
            "micah-hamstring",
        "walk-dog":
            // "walk-dog",
            "micah-walk-dog",
        "torso-rotation":
            // "torso-rotation",
            "micah-torso-rotation",
        "piriformis-stretch":
            // "piriformis-stretch",
            "micah-piriformis",
        "neck-stretch":
            // "neck-stretch",
            "micah-neck",
        "baby-pose":
            // "baby-pose",
            "micah-happy-baby",
        "knee-hug":
            // "knee-hug",
            "micah-knee-hug",
        "sleeping-pigeon":
            // "sleeping-pigeon",
            "micah-sleeping-pigeon",
        "pigeon-pose":
            // "pigeon-pose",
            "micah-pigeon",
    ]

    /// Workouts from yoga.json, streamed from https://vpn.getbend.co.uk/<folder>/.
    /// Key = the videoUrl in yoga.json; value = the video that plays.
    static let routines: [String: String] = [
        "https://vpn.getbend.co.uk/8-lower/lower-body-stretch-routine.mp4":
            // "https://vpn.getbend.co.uk/8-lower/lower-body-stretch-routine.mp4",
            "https://vpn.getbend.co.uk/8-lower/micah-lower-body-8min.mp4",
        "https://vpn.getbend.co.uk/8-upper/fix-shoulders-hunchback.mp4":
            // "https://vpn.getbend.co.uk/8-upper/fix-shoulders-hunchback.mp4",
            "https://vpn.getbend.co.uk/8-upper/micah-fix-shoulders-8min.mp4",
        "https://vpn.getbend.co.uk/8-upper-daily/8-min-upper-body-daily.mp4":
            // "https://vpn.getbend.co.uk/8-upper-daily/8-min-upper-body-daily.mp4",
            "https://vpn.getbend.co.uk/8-upper-daily/micah-good-posture-8min.mp4",
        "https://vpn.getbend.co.uk/10-full/standing-stretches-flexiblity.mp4":
            // "https://vpn.getbend.co.uk/10-full/standing-stretches-flexiblity.mp4",
            "https://vpn.getbend.co.uk/10-full/micah-full-body-standing-10min.mp4",
        "https://vpn.getbend.co.uk/10-lower/10-min-lower-body.mp4":
            // "https://vpn.getbend.co.uk/10-lower/10-min-lower-body.mp4",
            "https://vpn.getbend.co.uk/10-lower/micah-lower-body-10min.mp4",
        "https://vpn.getbend.co.uk/10-standing/perfect-standing-stretch.mp4":
            // "https://vpn.getbend.co.uk/10-standing/perfect-standing-stretch.mp4",
            "https://vpn.getbend.co.uk/10-standing/micah-perfect-standing-10min.mp4",
        "https://vpn.getbend.co.uk/10-standing-full/10-min-standing-full-body.mp4":
            // "https://vpn.getbend.co.uk/10-standing-full/10-min-standing-full-body.mp4",
            "https://vpn.getbend.co.uk/10-standing-full/micah-standing-full-body-10min.mp4",
        "https://vpn.getbend.co.uk/12-daily/daily-morning-stretch-a-w-u.mp4":
            // "https://vpn.getbend.co.uk/12-daily/daily-morning-stretch-a-w-u.mp4",
            "https://vpn.getbend.co.uk/12-daily/micah-daily-morning-12min.mp4",
        "https://vpn.getbend.co.uk/14-stretching/full-body-stretch-after-workout.mp4":
            // "https://vpn.getbend.co.uk/14-stretching/full-body-stretch-after-workout.mp4",
            "https://vpn.getbend.co.uk/14-stretching/micah-after-workout-14min.mp4",
        "https://vpn.getbend.co.uk/20-hip/20-min-hip-alignment.mp4":
            // "https://vpn.getbend.co.uk/20-hip/20-min-hip-alignment.mp4",
            "https://vpn.getbend.co.uk/20-hip/micah-hip-alignment-20min.mp4",
        "https://vpn.getbend.co.uk/20-splits/stretch-for-splits.mp4":
            // "https://vpn.getbend.co.uk/20-splits/stretch-for-splits.mp4",
            "https://vpn.getbend.co.uk/20-splits/micah-splits-20min.mp4",
        "https://vpn.getbend.co.uk/daily-routine/best-daily-stretching-routine.mp4":
            // "https://vpn.getbend.co.uk/daily-routine/best-daily-stretching-routine.mp4",
            "https://vpn.getbend.co.uk/daily-routine/micah-warm-up-8min.mp4",
        "https://vpn.getbend.co.uk/fix-forward-posture/fix-forward-head.mp4":
            // "https://vpn.getbend.co.uk/fix-forward-posture/fix-forward-head.mp4",
            "https://vpn.getbend.co.uk/fix-forward-posture/micah-forward-head-10min.mp4",
        "https://vpn.getbend.co.uk/back-neck-pain/rid-back-neck-pain.mp4":
            // "https://vpn.getbend.co.uk/back-neck-pain/rid-back-neck-pain.mp4",
            "https://vpn.getbend.co.uk/back-neck-pain/micah-back-neck-pain-8min.mp4",
        "https://vpn.getbend.co.uk/morning-stretch/every-day-morning-stretch.mp4":
            // "https://vpn.getbend.co.uk/morning-stretch/every-day-morning-stretch.mp4",
            "https://vpn.getbend.co.uk/morning-stretch/micah-wake-up-12min.mp4",
        "https://vpn.getbend.co.uk/period-pain/reduce-period-pain.mp4":
            // "https://vpn.getbend.co.uk/period-pain/reduce-period-pain.mp4",
            "https://vpn.getbend.co.uk/period-pain/micah-period-pain-15min.mp4",
        "https://vpn.getbend.co.uk/seated-full/seated-full-body-stretching.mp4":
            // "https://vpn.getbend.co.uk/seated-full/seated-full-body-stretching.mp4",
            "https://vpn.getbend.co.uk/seated-full/micah-seated-10min.mp4",
    ]

    /// The video to play for a name from Collection.swift or a videoUrl from yoga.json.
    /// Anything not listed above plays as it is.
    static func resolve(_ video: String) -> String {
        clips[video] ?? routines[video] ?? video
    }
}
