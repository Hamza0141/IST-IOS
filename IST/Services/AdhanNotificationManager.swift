import Foundation
import UserNotifications

@MainActor
final class AdhanNotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = AdhanNotificationManager()

    private let center = UNUserNotificationCenter.current()

    private override init() {
        super.init()
    }

    func configure() {
        DispatchQueue.main.async {
            UNUserNotificationCenter.current().delegate = self
           
        }
    }

    func requestPermission() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            
         
        }
    }

    func showPrayerNotificationNow(for prayer: PrayerName) {
        DispatchQueue.main.async {
            let content = UNMutableNotificationContent()
            content.title = "\(prayer.rawValue) Prayer Time"
            content.body = "It is time for \(prayer.rawValue) prayer."
            content.sound = .default

            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: 1,
                repeats: false
            )

            let request = UNNotificationRequest(
                identifier: "adhan_now_\(prayer.rawValue)_\(UUID().uuidString)",
                content: content,
                trigger: trigger
            )

            UNUserNotificationCenter.current().add(request) { error in
                
            }
        }
    }
//
//    func schedulePrayerNotifications(_ schedule: [ScheduledAdhan]) {
//        cancelPendingPrayerNotifications()
//
//        for item in schedule {
//            scheduleSingleNotification(for: item)
//        }
//
//        printPendingNotifications()
//    }

    private func scheduleSingleNotification(for item: ScheduledAdhan) {
        guard item.time > Date() else {
            
            return
        }

        DispatchQueue.main.async {
            let content = UNMutableNotificationContent()
            content.title = "\(item.prayer.rawValue) Prayer Time"
            content.body = "It is time for \(item.prayer.rawValue) prayer."
            content.sound = .default

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute, .second],
                from: item.time
            )

            let trigger = UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: false
            )

            let request = UNNotificationRequest(
                identifier: self.notificationID(for: item.prayer, date: item.time),
                content: content,
                trigger: trigger
            )

            UNUserNotificationCenter.current().add(request) { error in
                
            }
        }
    }

    func cancelPendingPrayerNotifications() {
        center.getPendingNotificationRequests { requests in
            let ids = requests
                .map { $0.identifier }
                .filter { $0.hasPrefix("adhan_notification_") }

            UNUserNotificationCenter.current()
                .removePendingNotificationRequests(withIdentifiers: ids)

            
        }
    }

    func cancelAllAdhanNotifications() {
        center.getPendingNotificationRequests { requests in
            let ids = requests
                .map { $0.identifier }
                .filter {
                    $0.hasPrefix("adhan_notification_") ||
                    $0.hasPrefix("adhan_now_")
                }

            UNUserNotificationCenter.current()
                .removePendingNotificationRequests(withIdentifiers: ids)

            
        }
    }

    func printPendingNotifications() {
        center.getPendingNotificationRequests { requests in
           

            
        }
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [.banner, .list, .sound]
    }

    private func notificationID(for prayer: PrayerName, date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd-HH-mm"

        return "adhan_notification_\(prayer.rawValue)_\(formatter.string(from: date))"
    }
}
