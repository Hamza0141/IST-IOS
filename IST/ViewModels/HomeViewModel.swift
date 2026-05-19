import Foundation
import CoreLocation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var prayerData: PrayerData?
    @Published var isLoading = false
    @Published var errorMessage: String?

    @Published var currentTimeText: String = ""
    @Published var meridiemText: String = ""
    @Published var gregorianDateText: String = ""
    @Published var hijriDateText: String = ""
    @Published var nextPrayerName: String = "--"
    @Published var nextPrayerCountdown: String = "--"

    @Published var isInsideMosque: Bool = false

    private let prayerService = PrayerTimeService()
    private let adhanTriggerManager = AdhanTriggerManager.shared
    private let bleManager = MosqueBLEManager.shared

    private let useTestPrayerTimes = false
    private var timerCancellable: AnyCancellable?

    init() {
        startClock()
    }

    // MARK: - Load Prayer Times
    func loadPrayerTimes(using location: CLLocation?) async {
        if useTestPrayerTimes {
            let data = makeTestPrayerData()
            prayerData = data

            let schedule = makeAdhanSchedule(from: data)
            adhanTriggerManager.updateSchedule(schedule)

            refreshTimeDerivedState()
            return
        }

        guard let location else {
            errorMessage = "Current location is not available yet."
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            let data = try await prayerService.fetchPrayerTimes(for: location)
            prayerData = data

            let schedule = makeAdhanSchedule(from: data)
            adhanTriggerManager.updateSchedule(schedule)

            refreshTimeDerivedState()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Clock
    private func startClock() {
        refreshTimeDerivedState()

        timerCancellable = Timer
            .publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.refreshTimeDerivedState()
            }
    }

    // MARK: - UI + Adhan + BLE
    private func refreshTimeDerivedState() {
        let now = Date()

        currentTimeText = PrayerTimeHelper.currentTimeText(from: now)
        meridiemText = PrayerTimeHelper.meridiemText(from: now)
        gregorianDateText = PrayerTimeHelper.gregorianDateText(from: now)
        hijriDateText = PrayerTimeHelper.hijriDateText(from: now)

        guard let prayerData else {
            nextPrayerName = "--"
            nextPrayerCountdown = "--"
            isInsideMosque = bleManager.isInsideMosque
            return
        }

        if let next = PrayerTimeHelper.nextPrayer(from: prayerData, now: now) {
            nextPrayerName = next.name
            nextPrayerCountdown = next.countdownText
        } else {
            nextPrayerName = "--"
            nextPrayerCountdown = "--"
        }

        let schedule = makeAdhanSchedule(from: prayerData)

        // 📡 BLE scanning window (10 min before → 10 min after)
        bleManager.updateScanningWindow(
            schedule: schedule,
            currentDate: now
        )
       
        // Sync BLE state
        isInsideMosque = bleManager.isInsideMosque

        // 🔥 Adhan trigger
//        adhanTriggerManager.checkSchedule(
//            currentDate: now,
//            isInsideMosque: isInsideMosque
//        )
    }

    // MARK: - Build Schedule
    private func makeAdhanSchedule(from prayerData: PrayerData) -> [ScheduledAdhan] {
        var schedule: [ScheduledAdhan] = []

        if let fajr = prayerDateToday(from: prayerData.timings.Fajr) {
            schedule.append(ScheduledAdhan(prayer: .fajr, time: fajr))
        }

        if let dhuhr = prayerDateToday(from: prayerData.timings.Dhuhr) {
            schedule.append(ScheduledAdhan(prayer: .dhuhr, time: dhuhr))
        }

        if let asr = prayerDateToday(from: prayerData.timings.Asr) {
            schedule.append(ScheduledAdhan(prayer: .asr, time: asr))
        }

        if let maghrib = prayerDateToday(from: prayerData.timings.Maghrib) {
            schedule.append(ScheduledAdhan(prayer: .maghrib, time: maghrib))
        }

        if let isha = prayerDateToday(from: prayerData.timings.Isha) {
            schedule.append(ScheduledAdhan(prayer: .isha, time: isha))
        }

        return schedule
    }

    // MARK: - Convert Time String → Date
    private func prayerDateToday(from timeText: String) -> Date? {
        let cleanTime = timeText
            .components(separatedBy: " ")
            .first?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? timeText

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        timeFormatter.locale = Locale(identifier: "en_US_POSIX")

        let todayText = dateFormatter.string(from: Date())
        return timeFormatter.date(from: "\(todayText) \(cleanTime)")
    }

    // MARK: - TEST DATA
    private func makeTestPrayerData() -> PrayerData {
        let now = Date()

        func timeAfter(minutes: Int) -> String {
            let date = Calendar.current.date(byAdding: .minute, value: minutes, to: now) ?? now
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            return formatter.string(from: date)
        }

        let json = """
        {
          "timings": {
            "Fajr": "\(timeAfter(minutes: 2))",
            "Sunrise": "\(timeAfter(minutes: 3))",
            "Dhuhr": "\(timeAfter(minutes: 4))",
            "Asr": "\(timeAfter(minutes: 6))",
            "Sunset": "\(timeAfter(minutes: 8))",
            "Maghrib": "\(timeAfter(minutes: 8))",
            "Isha": "\(timeAfter(minutes: 10))",
            "Imsak": "\(timeAfter(minutes: 1))",
            "Midnight": "\(timeAfter(minutes: 12))",
            "Firstthird": "\(timeAfter(minutes: 11))",
            "Lastthird": "\(timeAfter(minutes: 13))"
          },
          "date": {
            "readable": "Test Date",
            "hijri": {
              "date": "01-01-1447",
              "format": "DD-MM-YYYY",
              "day": "1",
              "weekday": {
                "en": "Monday",
                "ar": "الاثنين"
              },
              "month": {
                "number": 1,
                "en": "Muharram",
                "ar": "محرّم"
              },
              "year": "1447"
            }
          }
        }
        """

        let data = Data(json.utf8)
        return try! JSONDecoder().decode(PrayerData.self, from: data)
    }
}
