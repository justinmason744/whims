import SwiftUI
import UserNotifications
import UIKit

struct NotificationsView: View {
    enum PermissionState {
        case notDetermined
        case authorized
        case denied
        case provisional
        case ephemeral

        init(status: UNAuthorizationStatus) {
            switch status {
            case .notDetermined: self = .notDetermined
            case .denied: self = .denied
            case .authorized: self = .authorized
            case .provisional: self = .provisional
            case .ephemeral: self = .ephemeral
            @unknown default: self = .denied
            }
        }

        var message: String {
            switch self {
            case .notDetermined:
                return "Optional, but helpful: a gentle daily nudge and a soft evening check-in."
            case .authorized, .provisional, .ephemeral:
                return "Notifications are on. You’re set for gentle daily support."
            case .denied:
                return "Notifications are currently off in system settings."
            }
        }

        var buttonTitle: String {
            switch self {
            case .notDetermined:
                return "Turn on notifications"
            case .authorized, .provisional, .ephemeral:
                return "Manage in Settings"
            case .denied:
                return "Open Settings"
            }
        }
    }

    @Environment(WhimStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var permissionState: PermissionState = .notDetermined
    @State private var showPhone = false
    @State private var showFirstCard = false
    @State private var showSecondCard = false

    private var isCompletedToday: Bool {
        let calendar = Calendar.current
        return store.completedWhims.contains { calendar.isDateInToday($0.date) }
    }

    @ViewBuilder
    private var pageBackground: some View {
        if isCompletedToday {
            LinearGradient(
                colors: [Color(hex: "0E5D85"), Color(hex: "024A6D")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        } else {
            Color.whimBlueBg.ignoresSafeArea()
        }
    }

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                topBar

                VStack(spacing: 6) {
                    Text("Notifications")
                        .font(.instrumentSerifItalic(34))
                        .foregroundStyle(isCompletedToday ? Color.white.opacity(0.95) : Color.whimNearBlack)
                }
                .padding(.top, 2)

                mockPhone
                    .padding(.top, 6)
                    .padding(.horizontal, 34)
                    .opacity(showPhone ? 1 : 0)
                    .offset(y: showPhone ? 0 : 16)

                Text("Examples of what Whims might send")
                    .instrumentSansFont(12)
                    .foregroundStyle(isCompletedToday ? Color.white.opacity(0.7) : Color.whimNearBlack.opacity(0.46))
                    .padding(.top, 6)

                notificationInfoBlock
                    .padding(.top, 6)
                    .padding(.horizontal, 20)

                VStack(spacing: 10) {
                    WhimButton(title: permissionState.buttonTitle) {
                        performPrimaryAction()
                    }
                    .accessibilityHint("Updates your notification permission")
                    .padding(.horizontal, 24)

                    if permissionState == .denied {
                        Text("Notifications are currently off in iOS Settings.")
                            .instrumentSansFont(12)
                            .foregroundStyle(isCompletedToday ? Color.white.opacity(0.72) : Color.whimNearBlack.opacity(0.56))
                    }
                }
                .padding(.top, 10)

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(pageBackground)
        }
        .navigationBarHidden(true)
        .task {
            await refreshPermissionState()
            animateEntranceIfNeeded()
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                Task {
                    await refreshPermissionState()
                }
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20))
                    .foregroundStyle(isCompletedToday ? Color.white.opacity(0.95) : Color.whimNearBlack)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            Spacer()
        }
        .frame(height: 44)
        .padding(.horizontal, 24)
        .padding(.top, 4)
    }

    private var mockPhone: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 48)
                .fill(Color.whimNearBlack)
                .frame(maxWidth: 320)
                .frame(height: 236)

            RoundedRectangle(cornerRadius: 48)
                .fill(Color.whimPaper)
                //.padding(12)
                .frame(height: 236)
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(Color.whimNearBlack.opacity(0.8))
                        .frame(width: 95, height: 24)
                        //.padding(.top, 12)
                }
                .overlay {
                    VStack(spacing: 10) {
                        Spacer().frame(height: 18)

                        notificationPreview(
                            time: "10:00 AM",
                            title: "Text an old friend.",
                            body: "Today’s whim is ready!"
                        )
                        .opacity(showFirstCard ? 1 : 0)
                        .offset(y: showFirstCard ? 0 : 12)

                        notificationPreview(
                            time: "9:00 PM",
                            title: "How did it go?",
                            body: "Capture a reflection while it’s fresh."
                        )
                        .opacity(showSecondCard ? 1 : 0)
                        .offset(y: showSecondCard ? 0 : 12)

                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 14)
                }
        }
        .shadow(color: .black.opacity(0.14), radius: 16, y: 6)
    }

    private var notificationInfoBlock: some View {
        VStack(spacing: 6) {
            notificationInfoRow(
                time: "Morning · around 10:00 AM",
                title: "Daily whim",
                detail: "A prompt when today’s whim is ready."
            )
            notificationInfoRow(
                time: "Evening · around 9:00 PM",
                title: "Reflection reminder",
                detail: "A gentle nudge to capture how it went."
            )
        }
    }

    private func notificationInfoRow(time: String, title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(time)
                .instrumentSansMediumFont(11)
                .foregroundStyle(isCompletedToday ? Color.white.opacity(0.72) : Color.whimNearBlack.opacity(0.55))

            Text(title)
                .instrumentSansSemiBoldFont(14)
                .foregroundStyle(isCompletedToday ? Color.white.opacity(0.96) : Color.whimNearBlack)

            Text(detail)
                .instrumentSansFont(12)
                .foregroundStyle(isCompletedToday ? Color.white.opacity(0.76) : Color.whimNearBlack.opacity(0.63))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isCompletedToday ? Color.white.opacity(0.1) : Color.whimPaper.opacity(0.72))
        )
    }

    private func notificationPreview(time: String, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                iconView

                Text("Whims")
                    .instrumentSansSemiBoldFont(12)
                    .foregroundStyle(Color.whimNearBlack.opacity(0.7))

                Spacer()

                Text(time)
                    .instrumentSansFont(11)
                    .foregroundStyle(Color.whimNearBlack.opacity(0.45))
            }

            Text(title)
                .instrumentSansSemiBoldFont(14)
                .foregroundStyle(Color.whimNearBlack)

            Text(body)
                .instrumentSansFont(13)
                .foregroundStyle(Color.whimNearBlack.opacity(0.66))
                .lineLimit(2)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.82))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.whimNearBlack.opacity(0.08), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.04), radius: 5, y: 1)
    }

    @ViewBuilder
    private var iconView: some View {
        // Prefer the app icon if directly accessible at runtime; otherwise use branded illustration.
        if let appIconImage = UIImage(named: "AppIcon") {
            Image(uiImage: appIconImage)
                .resizable()
                .scaledToFill()
                .frame(width: 24, height: 24)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        } else {
            Image("flower")
                .resizable()
                .scaledToFill()
                .frame(width: 24, height: 24)
                .padding(2)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.whimBlueBg)
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
    }

    private func performPrimaryAction() {
        switch permissionState {
        case .notDetermined:
            Task {
                _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
                await refreshPermissionState()
            }
        case .authorized, .denied, .provisional, .ephemeral:
            openAppSettings()
        }
    }

    private func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString), UIApplication.shared.canOpenURL(url) else {
            return
        }
        UIApplication.shared.open(url)
    }

    private func refreshPermissionState() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        permissionState = PermissionState(status: settings.authorizationStatus)
    }

    private func animateEntranceIfNeeded() {
        guard !showPhone else { return }
        if reduceMotion {
            showPhone = true
            showFirstCard = true
            showSecondCard = true
        } else {
            withAnimation(.easeOut(duration: 0.35)) {
                showPhone = true
            }
            withAnimation(.easeOut(duration: 0.3).delay(0.12)) {
                showFirstCard = true
            }
            withAnimation(.easeOut(duration: 0.3).delay(0.2)) {
                showSecondCard = true
            }
        }
    }
}

#Preview("Notifications") {
    NavigationStack {
        NotificationsView()
    }
}

#Preview("Notifications - Large Type") {
    NavigationStack {
        NotificationsView()
    }
    .environment(\.dynamicTypeSize, .accessibility3)
}
