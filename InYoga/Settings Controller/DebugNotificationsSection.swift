#if DEBUG
import SliceUI
import SwiftUI
import UIKit

/// Settings › Notifications (debug). Only in debug builds (running from Xcode),
/// never in TestFlight or App Store builds.
struct DebugNotificationsSection: View {
    @State private var status: [String] = []
    @State private var token: String?
    @State private var message: String?

    var body: some View {
        GroupedSection(headerText: Text(verbatim: "Notifications (debug)"),
                       footerText: Text(verbatim: "Local test: lock the phone or go to the Home Screen within 5 seconds. Push test: copy the token, then Firebase › Messaging › New campaign › Send test message.")) {
            Button {
                Task {
                    let ok = await PushNotifications.shared.debugScheduleLocalTest()
                    message = ok ? "Test notification in 5 seconds" : "Couldn't schedule: check permission"
                    status = await PushNotifications.shared.debugStatus()
                }
            } label: {
                Row(icon: "bell.badge", iconTint: .accent, title: Text(verbatim: "Send test notification"),
                    meta: message ?? "Arrives in 5 seconds") { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("debugTestNotification")
            RowDivider()
            Button {
                Task {
                    token = await PushNotifications.shared.debugFCMToken()
                    if let token { UIPasteboard.general.string = token }
                }
            } label: {
                Row(icon: "doc.on.doc", iconTint: .accent, title: Text(verbatim: "Copy Firebase token"),
                    meta: token.map { "Copied: \($0.prefix(18))…" } ?? "For a push test from Firebase") { EmptyView() }
            }
            .buttonStyle(.plain)
            ForEach(status, id: \.self) { line in
                RowDivider()
                Text(verbatim: line).font(.caption.monospaced()).foregroundStyle(.secondary)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .task { status = await PushNotifications.shared.debugStatus() }
    }
}
#endif
