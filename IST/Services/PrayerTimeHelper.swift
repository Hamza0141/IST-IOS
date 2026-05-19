//
//  PrayerTimeHelper.swift
//  IST
//
//  Created by hamzamac on 4/22/26.
//

import Foundation

struct PrayerTimeHelper {
    struct NextPrayerResult {
        let name: String
        let countdownText: String
        let targetDate: Date
    }

    static func currentTimeText(from date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm"
        return formatter.string(from: date)
    }

    static func meridiemText(from date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "a"
        return formatter.string(from: date)
    }

    static func gregorianDateText(from date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        return formatter.string(from: date)
    }

    static func hijriDateText(from date: Date = Date()) -> String {
        let hijriCalendar = Calendar(identifier: .islamicUmmAlQura)
        let formatter = DateFormatter()
        formatter.calendar = hijriCalendar
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: date)
    }

    static func nextPrayer(
        from prayerData: PrayerData,
        now: Date = Date()
    ) -> NextPrayerResult? {
        let calendar = Calendar.current

        let todayCandidates: [(String, String)] = [
            ("Fajr", prayerData.timings.Fajr),
            ("Dhuhr", prayerData.timings.Dhuhr),
            ("Asr", prayerData.timings.Asr),
            ("Maghrib", prayerData.timings.Maghrib),
            ("Isha", prayerData.timings.Isha)
        ]

        for (name, timeString) in todayCandidates {
            if let prayerDate = makeDate(from: timeString, baseDate: now, calendar: calendar),
               prayerDate > now {
                return NextPrayerResult(
                    name: name,
                    countdownText: countdownString(from: now, to: prayerDate),
                    targetDate: prayerDate
                )
            }
        }

        guard
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: now),
            let tomorrowFajr = makeDate(from: prayerData.timings.Fajr, baseDate: tomorrow, calendar: calendar)
        else {
            return nil
        }

        return NextPrayerResult(
            name: "Fajr",
            countdownText: countdownString(from: now, to: tomorrowFajr),
            targetDate: tomorrowFajr
        )
    }

    static func makeDate(from timeString: String, baseDate: Date, calendar: Calendar) -> Date? {
        let cleaned = cleanPrayerTime(timeString)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")

        let formats = ["HH:mm", "h:mm a", "hh:mm a"]

        for format in formats {
            formatter.dateFormat = format
            if let parsedTime = formatter.date(from: cleaned) {
                let timeComponents = calendar.dateComponents([.hour, .minute], from: parsedTime)
                let dateComponents = calendar.dateComponents([.year, .month, .day], from: baseDate)

                var merged = DateComponents()
                merged.year = dateComponents.year
                merged.month = dateComponents.month
                merged.day = dateComponents.day
                merged.hour = timeComponents.hour
                merged.minute = timeComponents.minute

                if let finalDate = calendar.date(from: merged) {
                    return finalDate
                }
            }
        }

        return nil
    }

    static func countdownString(from now: Date, to target: Date) -> String {
        let seconds = max(0, Int(target.timeIntervalSince(now)))
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60

        return "in \(hours)h \(minutes)m"
    }

    private static func cleanPrayerTime(_ raw: String) -> String {
        raw
            .replacingOccurrences(of: " (CDT)", with: "")
            .replacingOccurrences(of: " (CST)", with: "")
            .replacingOccurrences(of: " (EDT)", with: "")
            .replacingOccurrences(of: " (EST)", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
