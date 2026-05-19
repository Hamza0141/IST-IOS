//
//  HomeView.swift
//  IST
//

import SwiftUI
import Combine
import UserNotifications

struct HomeView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var viewModel = HomeViewModel()
    @EnvironmentObject var themeVM: ThemeViewModel
    @StateObject private var bleManager = MosqueBLEManager.shared
    @StateObject private var adhanTriggerManager = AdhanTriggerManager.shared
    private let notificationManager = AdhanNotificationManager.shared
    @ObservedObject private var adhanSettings = AdhanSettings.shared


    var body: some View {
        mainContent
            .background(appBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    AppHeader(
                        title: "Islamic Society of Tulsa",
                        subtitle: "Smart Mosque System"
                    )
                }
            }
            .task {
                setupHome()
            }
            .onChange(of: locationManager.currentLocation) { _, newLocation in
                Task {
                    await viewModel.loadPrayerTimes(using: newLocation)
                }
            }
            .onReceive(viewModel.$prayerData.compactMap { $0 }) { newPrayerData in
                handlePrayerDataChange(newPrayerData)
            }
    }
    


    private var mainContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                topDivider
                clockSection
                mosqueStatusSection
             
                prayerContentSection
             
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    private var clockSection: some View {
        AnalogClockCard(
            currentTimeText: viewModel.currentTimeText,
            meridiemText: viewModel.meridiemText,
            hijriText: viewModel.hijriDateText,
            gregorianText: viewModel.gregorianDateText,
            nextPrayerName: viewModel.nextPrayerName,
            nextPrayerCountdown: viewModel.nextPrayerCountdown
        )
    }

    private var mosqueStatusSection: some View {
        SilentModeBanner(
            text: bleManager.isInsideMosque
            ? "Inside Mosque · Please keep phone silent"
            : "Outside Mosque"
        )
    }


    
    @ViewBuilder
    private var prayerContentSection: some View {
        if let prayerData = viewModel.prayerData {
            prayerTimesSection(prayerData)
        } else if viewModel.isLoading {
            loadingSection
        } else if let error = viewModel.errorMessage {
            errorSection(error)
        }
    }

    private var loadingSection: some View {
        ProgressView("Loading prayer times...")
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.cardBackground(themeVM.isNightMode))
            .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    private func errorSection(_ message: String) -> some View {
        Text(message)
            .foregroundColor(.red)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.cardBackground(themeVM.isNightMode))
            .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    private func setupHome() {
        notificationManager.configure()
        notificationManager.requestPermission()

        locationManager.requestPermission()
        locationManager.requestCurrentLocation()

        bleManager.prepare()
    }

    private func handlePrayerDataChange(_ prayerData: PrayerData) {
        let schedule = makeAdhanSchedule(from: prayerData)

        adhanTriggerManager.updateSchedule(schedule)
//        notificationManager.schedulePrayerNotifications(schedule)

        
    }

    private func prayerTimesSection(_ prayerData: PrayerData) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            prayerTimesHeader
            prayerRows(prayerData)
        }
        .padding(18)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    private var prayerTimesHeader: some View {
        HStack(spacing: 12) {
            Text("Prayer Times")
                .font(.headline)
                .fontWeight(.bold)

            Spacer()

            Text("Adhan")
                .font(.headline)
                .fontWeight(.bold)
                .frame(width: 70)

            Spacer()
                .frame(width: 34)
        }
    }

    private func prayerRows(_ prayerData: PrayerData) -> some View {
        VStack(spacing: 12) {
            prayerRow(
                name: "Fajr",
                time: prayerData.timings.Fajr,
                isOn: $adhanSettings.fajrEnabled
            )

            prayerRow(
                name: "Dhuhr",
                time: prayerData.timings.Dhuhr,
                isOn: $adhanSettings.dhuhrEnabled
            )

            prayerRow(
                name: "Asr",
                time: prayerData.timings.Asr,
                isOn: $adhanSettings.asrEnabled
            )

            prayerRow(
                name: "Maghrib",
                time: prayerData.timings.Maghrib,
                isOn: $adhanSettings.maghribEnabled
            )

            prayerRow(
                name: "Isha",
                time: prayerData.timings.Isha,
                isOn: $adhanSettings.ishaEnabled
            )
        }
    }

    private func prayerRow(
        name: String,
        time: String,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 12) {
            prayerNameBlock(name: name, time: time)

            Spacer()

            Text(formatPrayerTime(time))
                .font(.subheadline)
                .fontWeight(.bold)

            speakerToggleButton(isOn: isOn)
        }
        .padding(.vertical, 8)
    }

    private func prayerNameBlock(name: String, time: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name)
                .font(.subheadline)
                .fontWeight(.semibold)

            Text("Iqamah: \(dummyIqamahTime(from: time))")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private func speakerToggleButton(isOn: Binding<Bool>) -> some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
            Image(systemName: isOn.wrappedValue ? "speaker.wave.2.fill" : "speaker.slash.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(isOn.wrappedValue ? .green : .gray)
                .frame(width: 34, height: 34)
                .background(
                    Circle()
                        .fill(isOn.wrappedValue ? Color.green.opacity(0.16) : Color.gray.opacity(0.14))
                )
        }
    }



    private func makeAdhanSchedule(from prayerData: PrayerData) -> [ScheduledAdhan] {
        [
            makeScheduledAdhan(prayer: .fajr, timeText: prayerData.timings.Fajr),
            makeScheduledAdhan(prayer: .dhuhr, timeText: prayerData.timings.Dhuhr),
            makeScheduledAdhan(prayer: .asr, timeText: prayerData.timings.Asr),
            makeScheduledAdhan(prayer: .maghrib, timeText: prayerData.timings.Maghrib),
            makeScheduledAdhan(prayer: .isha, timeText: prayerData.timings.Isha)
        ]
        .compactMap { $0 }
    }

    private func makeScheduledAdhan(
        prayer: PrayerName,
        timeText: String
    ) -> ScheduledAdhan? {
        let cleaned = cleanTime(timeText)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm"

        guard let timeOnlyDate = formatter.date(from: cleaned) else {
            
            return nil
        }

        let calendar = Calendar.current

        let hour = calendar.component(.hour, from: timeOnlyDate)
        let minute = calendar.component(.minute, from: timeOnlyDate)

        var components = calendar.dateComponents(
            [.year, .month, .day],
            from: Date()
        )

        components.hour = hour
        components.minute = minute
        components.second = 0

        guard let finalDate = calendar.date(from: components) else {
            print("❌ Failed to build final prayer date:", prayer.rawValue)
            return nil
        }

        return ScheduledAdhan(
            prayer: prayer,
            time: finalDate
        )
    }

    private func formatPrayerTime(_ value: String) -> String {
        let cleaned = cleanTime(value)

        let inputFormatter = DateFormatter()
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        inputFormatter.dateFormat = "HH:mm"

        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")
        outputFormatter.dateFormat = "h:mm a"

        if let date = inputFormatter.date(from: cleaned) {
            return outputFormatter.string(from: date)
        }

        return cleaned
    }

    private func dummyIqamahTime(from value: String) -> String {
        let cleaned = cleanTime(value)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm"

        guard let date = formatter.date(from: cleaned),
              let iqamah = Calendar.current.date(byAdding: .minute, value: 15, to: date)
        else {
            return "--"
        }

        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")
        outputFormatter.dateFormat = "h:mm a"

        return outputFormatter.string(from: iqamah)
    }

    private func cleanTime(_ value: String) -> String {
        value
            .replacingOccurrences(of: " (CST)", with: "")
            .replacingOccurrences(of: " (CDT)", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var topDivider: some View {
        Rectangle()
            .fill(themeVM.isNightMode ? Color.white.opacity(0.18) : Color.black.opacity(0.12))
            .frame(height: 1)
            .padding(.top, 4)
    }

    private var appBackground: some View {
        Color(themeVM.isNightMode ? .black : .systemGray6)
            .ignoresSafeArea()
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(ThemeViewModel())
    }
}
