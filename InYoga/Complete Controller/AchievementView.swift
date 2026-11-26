import Lottie
import SliceUI
import SwiftUI

/// The achievement screen after a workout: celebration, streak and progress,
/// a badge at milestones, sharing with friends and rating.
struct AchievementView: View {
    let workoutName: String
    let progress: ProgressStore.Snapshot
    var onShare: (UIImage, String) -> Void
    var onRate: () -> Void
    var onDone: () -> Void

    private let blue = Color(hex: "#3E8CF7")
    private let violet = Color(hex: "#6842FF")

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            LottieView(animation: .named("confetti-two"))
                .playing(loopMode: .loop)
                .allowsHitTesting(false)
                .ignoresSafeArea()
                .accessibilityHidden(true)

            ScrollView {
                VStack(spacing: 18) {
                    Image("trophy-image")
                        .resizable().scaledToFit()
                        .frame(height: 150)
                        .padding(.top, 24)
                        .accessibilityHidden(true)

                    VStack(spacing: 6) {
                        Text("Workout complete!")
                            .font(urbanist(30, .bold))
                            .foregroundStyle(blue)
                        Text(workoutName)
                            .font(urbanist(18, .medium))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    if let badge = progress.newMilestone {
                        Label("New badge: \(badge.title)", systemImage: "rosette")
                            .font(urbanist(16, .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16).padding(.vertical, 8)
                            .background(violet, in: Capsule())
                    }

                    HStack(spacing: 10) {
                        stat(value: "\(progress.streak)", label: progress.streak == 1 ? "day streak" : "days streak", symbol: "flame.fill", tint: .orange)
                        stat(value: "\(progress.minutes)", label: "minutes", symbol: "timer", tint: blue)
                        stat(value: "\(progress.sessions)", label: progress.sessions == 1 ? "workout" : "workouts", symbol: "checkmark.seal.fill", tint: violet)
                    }

                    week

                    VStack(spacing: 10) {
                        Button {
                            onShare(shareImage(), shareMessage)
                        } label: {
                            Label("Share with friends", systemImage: "square.and.arrow.up")
                                .font(urbanist(17, .bold))
                                .frame(maxWidth: .infinity, minHeight: 56)
                                .foregroundStyle(.white)
                                .background(Image("main-gradient-image").resizable())
                                .clipShape(Capsule())
                        }
                        .accessibilityIdentifier("shareAchievement")

                        Button(action: onDone) {
                            Text("Done")
                                .font(urbanist(17, .bold))
                                .frame(maxWidth: .infinity, minHeight: 56)
                                .foregroundStyle(.white)
                                .background(Color(hex: "#1D1D1D"), in: Capsule())
                        }
                        .accessibilityIdentifier("achievementDone")

                        Button(action: onRate) {
                            Label("Enjoying GetBend? Rate us", systemImage: "star.fill")
                                .font(urbanist(15, .semibold))
                                .foregroundStyle(blue)
                                .frame(minHeight: 44)
                        }
                        .accessibilityIdentifier("rateFromAchievement")
                    }
                    .padding(.top, 6)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
        .preferredColorScheme(.light)
    }

    private func stat(value: String, label: String, symbol: String, tint: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol).font(.system(size: 20)).foregroundStyle(tint)
            Text(value).font(urbanist(26, .bold)).foregroundStyle(.primary)
            Text(label).font(urbanist(13, .medium)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 104)
        .background(Color(hex: "#F5F5F7"), in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }

    /// The last 7 days, today on the right.
    private var week: some View {
        let letters = Self.dayLetters()
        return VStack(alignment: .leading, spacing: 10) {
            Text("This week").font(urbanist(16, .bold))
            HStack {
                ForEach(0..<7, id: \.self) { i in
                    VStack(spacing: 6) {
                        Circle()
                            .fill(progress.week[i] ? violet : Color(hex: "#ECE8FF"))
                            .frame(width: 32, height: 32)
                            .overlay {
                                if progress.week[i] {
                                    Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(.white)
                                }
                            }
                        Text(letters[i]).font(urbanist(12, .semibold)).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .background(Color(hex: "#F0ECFF"), in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Worked out on \(progress.week.filter { $0 }.count) of the last 7 days")
    }

    static func dayLetters(today: Date = .now, calendar: Calendar = .current) -> [String] {
        let f = DateFormatter()
        f.calendar = calendar
        f.setLocalizedDateFormatFromTemplate("EEEEE")
        return (0..<7).reversed().map { back in
            f.string(from: calendar.date(byAdding: .day, value: -back, to: today) ?? today)
        }
    }

    var shareMessage: String {
        let streak = progress.streak > 1 ? " 🔥 \(progress.streak)-day streak!" : ""
        return "I just finished \(workoutName) on GetBend.\(streak) Stretch with me: \(appUrl)"
    }

    /// A square card with the achievement, for Instagram, WhatsApp, Messages, Mail…
    @MainActor
    func shareImage() -> UIImage {
        let renderer = ImageRenderer(content: ShareCard(workoutName: workoutName, progress: progress))
        renderer.scale = 3
        return renderer.uiImage ?? UIImage()
    }
}

/// The picture that's shared (360×360 pt, rendered at 3x).
struct ShareCard: View {
    let workoutName: String
    let progress: ProgressStore.Snapshot

    var body: some View {
        ZStack {
            Image("advice-purple-background-image").resizable().scaledToFill()
            VStack(spacing: 12) {
                Text("GetBend").font(urbanist(22, .heavy)).foregroundStyle(.white.opacity(0.9))
                Text("Workout complete!").font(urbanist(30, .bold)).foregroundStyle(.white)
                Text(workoutName).font(urbanist(18, .semibold)).foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center).lineLimit(2)
                HStack(spacing: 22) {
                    cardStat("\(progress.streak)", progress.streak == 1 ? "day streak" : "days streak")
                    cardStat("\(progress.minutes)", "minutes")
                    cardStat("\(progress.sessions)", progress.sessions == 1 ? "workout" : "workouts")
                }
                .padding(.top, 6)
                Text("Stretch with me on the App Store").font(urbanist(13, .medium)).foregroundStyle(.white.opacity(0.85))
                    .padding(.top, 8)
            }
            .padding(24)
        }
        .frame(width: 360, height: 360)
        .clipped()
    }

    private func cardStat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(urbanist(30, .heavy)).foregroundStyle(.white)
            Text(label).font(urbanist(12, .medium)).foregroundStyle(.white.opacity(0.85))
        }
    }
}

private func urbanist(_ size: CGFloat, _ weight: Font.Weight) -> Font {
    .custom("Urbanist", size: size).weight(weight)
}
