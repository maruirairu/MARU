import UserNotifications

final class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationService()
    private let center = UNUserNotificationCenter.current()

    func setup() { center.delegate = self }

    func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func isAuthorized() async -> Bool {
        await center.notificationSettings().authorizationStatus == .authorized
    }

    func cancelPending() { center.removeAllPendingNotificationRequests() }

    func send(threshold: Int, at date: Date? = nil) {
        let titles = [30: "Peringatan awal", 20: "Listrik rendah", 10: "Peringatan kritis", 5: "Segera isi token listrik"]
        let content = UNMutableNotificationContent()
        content.title = titles[threshold] ?? "TokenWatch"
        content.body = date == nil
            ? "Sisa listrik sudah \(threshold)% atau kurang."
            : "Diperkirakan sisa listrik mencapai \(threshold)%. Cek meteran Anda."
        content.sound = .default
        let trigger = date.map {
            UNTimeIntervalNotificationTrigger(timeInterval: max(1, $0.timeIntervalSinceNow), repeats: false)
        }
        center.add(UNNotificationRequest(identifier: "tw-\(threshold)", content: content, trigger: trigger))
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
