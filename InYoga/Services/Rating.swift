import SliceRating

extension RatingMoment {
    /// A workout or stretch finished (the achievement screen).
    static let workoutDone = RatingMoment("workoutDone")
}

/// When GetBend asks for an App Store rating: on the achievement screen
/// after the 2nd finished workout, then after the 10th if at least 60 days
/// have passed. Never twice in one app version (SliceRating), never after the
/// paywall (the achievement screen never follows it), and iOS itself shows
/// the pop-up at most 3 times a year.
enum Rating {
    static let prompt = RatingPrompt(
        steps: [
            RatingStep(after: .workoutDone, count: 2),
            RatingStep(after: .workoutDone, count: 10, daysSinceLastAsk: 60),
        ],
        keyPrefix: "getbendRating"
    )
}
