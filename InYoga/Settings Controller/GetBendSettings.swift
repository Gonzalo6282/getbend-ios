import SliceAnalytics
import SlicePurchases
import SliceUI
import SwiftUI
import UIKit

/// GetBend's look for SliceUI screens: the app's blue and Urbanist.
extension SliceTheme {
    static let getBend = SliceTheme.system(
        accent: Color(hex: "#3E8CF7"),
        text: .custom("Urbanist"),
        display: .custom("Urbanist")
    )
}

extension AppIdentity {
    static let getBend = AppIdentity(
        name: "GetBend",
        company: "Slice of Life Ltd",
        appStoreID: "6741329567",
        supportEmail: contactEmail,
        privacyURL: URL(string: privacyPolicyUrl)!,
        termsURL: URL(string: termsOfUseUrl)!
    )
}

/// The Settings screen (SliceLibrary's StandardSettings) with GetBend's own
/// sections: the Premium card (free users) and Profile.
struct GetBendSettingsView: View {
    var onUpgrade: () -> Void
    var onEditProfile: () -> Void
    var onClose: () -> Void

    @State private var purchases = PurchaseManager.shared
    @Environment(\.sliceTheme) private var theme

    private static var debugSection: AnyView? {
        #if DEBUG
        AnyView(DebugNotificationsSection())
        #else
        nil
        #endif
    }

    @AppStorage(BackgroundMusic.settingKey) private var musicOn = true

    var body: some View {
        NavigationStack {
            StandardSettings(
                app: .getBend,
                purchases: SettingsPurchases(
                    isPremium: { PurchaseManager.shared.isPremium },
                    restore: { await PurchaseManager.shared.restore() },
                    upgrade: onUpgrade,
                    premiumText: "Every workout and stretch is unlocked.",
                    plansText: "Free: the first workout and the first stretch. Premium: every workout and stretch, with new routines as they arrive."
                ),
                analytics: SettingsAnalytics(
                    isOn: { AppAnalytics.shared.isEnabled },
                    setOn: { AppAnalytics.shared.setConsent($0) }
                ),
                help: SettingsHelp(
                    faqs: [
                        .init("How do I cancel my subscription?", "Open the Settings app on your iPhone, tap your name, then Subscriptions, and choose GetBend. Deleting the app does not cancel it."),
                        .init("I already pay. How do I get Premium back?", "Tap Restore purchases above, signed in with the same Apple ID you used to subscribe."),
                        .init("Do I need equipment?", "No. Every routine can be done at home, most of them on a mat or a carpet."),
                    ],
                    reportTopics: ["Videos", "Subscription", "Something else"],
                    reportFooter: "We reply within 24 hours."
                ),
                share: SettingsShare(message: "I'm stretching with GetBend. Try it: \(appUrl)"),
                debug: Self.debugSection
            ) {
                if !purchases.isPremium {
                    Button(action: onUpgrade) {
                        HStack(spacing: 12) {
                            Text(verbatim: "PRO")
                                .font(.custom("Urbanist", size: 16).weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 60, height: 30)
                                .background(Color(hex: "#FFCC00"), in: RoundedRectangle(cornerRadius: 8))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Upgrade to Premium").font(.custom("Urbanist", size: 18).weight(.semibold))
                                Text("Unlock every workout and stretch").font(.custom("Urbanist", size: 13))
                            }
                            .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "chevron.right.circle.fill").foregroundStyle(.white)
                        }
                        .padding(14)
                        .background(Image("advice-purple-background-image").resizable().scaledToFill())
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .accessibilityIdentifier("upgradeToPremium")
                }
                GroupedSection(headerText: Text("Workouts")) {
                    Row(icon: "music.note", iconTint: .accent, title: Text("Background music"),
                        meta: "Calm music during workouts and stretches", showsChevron: false) {
                        Toggle("Background music", isOn: $musicOn).labelsHidden()
                    }
                }
                GroupedSection(headerText: Text("Profile")) {
                    Button(action: onEditProfile) {
                        Row(icon: "person.crop.circle", iconTint: .accent, title: Text("Edit profile"),
                            meta: "Name, goals and level", showsChevron: true) { EmptyView() }
                    }
                    .buttonStyle(.plain)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onClose) { Image(systemName: "xmark") }
                        .accessibilityLabel("Close")
                }
            }
        }
        .sliceTheme(.getBend)
        .preferredColorScheme(.light)
    }
}

extension UIViewController {
    /// Shows Settings. As in GetBend 1.0, closing it as a free user opens the paywall.
    func presentGetBendSettings(onUpgrade: @escaping () -> Void, onEditProfile: @escaping () -> Void) {
        var host: UIHostingController<GetBendSettingsView>?
        let view = GetBendSettingsView(
            onUpgrade: { host?.dismiss(animated: true) { onUpgrade() } },
            onEditProfile: { host?.dismiss(animated: true) { onEditProfile() } },
            onClose: {
                host?.dismiss(animated: true) {
                    Premium.check { isPremium in if !isPremium { onUpgrade() } }
                }
            }
        )
        host = UIHostingController(rootView: view)
        // iPad: a sheet in the middle of the screen; iPhone: full screen as before.
        host?.modalPresentationStyle = UIDevice.isPad ? .pageSheet : .fullScreen
        host?.isModalInPresentation = true
        if let host { present(host, animated: true) }
    }
}
