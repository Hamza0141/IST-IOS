//
//  PrayerTimesCard.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import SwiftUI

struct PrayerTimesCard: View {
    let prayerData: PrayerData
    @EnvironmentObject var themeVM: ThemeViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Prayer Times")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color.primaryText(themeVM.isNightMode))

            headerRow

            VStack(spacing: 0) {
                PrayerTimeRow(icon: "sunrise.fill", iconColor: .green, name: "Fajr", adhan: prayerData.timings.Fajr, iqamah: "6:20 AM")
                PrayerTimeRow(icon: "sun.max.fill", iconColor: .yellow, name: "Dhuhr", adhan: prayerData.timings.Dhuhr, iqamah: "12:20 PM")
                PrayerTimeRow(icon: "sun.and.horizon.fill", iconColor: .orange, name: "Asr", adhan: prayerData.timings.Asr, iqamah: "2:00 PM")
                PrayerTimeRow(icon: "sunset.fill", iconColor: .red, name: "Maghrib", adhan: prayerData.timings.Maghrib, iqamah: prayerData.timings.Maghrib)
                PrayerTimeRow(icon: "moon.stars.fill", iconColor: .indigo, name: "Isha", adhan: prayerData.timings.Isha, iqamah: "6:15 PM", showDivider: false)
            }
        }
        .padding(20)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1)
        )
    }

    private var headerRow: some View {
        HStack {
            Text("Salah")
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("Adhan")
                .frame(maxWidth: .infinity, alignment: .center)

            Text("Iqamah")
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .font(.system(size: 17, weight: .medium))
        .foregroundColor(Color.secondaryText(themeVM.isNightMode))
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(themeVM.isNightMode ? Color.white.opacity(0.05) : Color(red: 0.97, green: 0.97, blue: 0.95))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

private struct PrayerTimeRow: View {
    let icon: String
    let iconColor: Color
    let name: String
    let adhan: String
    let iqamah: String
    var showDivider: Bool = true

    @EnvironmentObject var themeVM: ThemeViewModel

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: icon)
                        .foregroundColor(iconColor)
                        .frame(width: 28)

                    Text(name)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color.primaryText(themeVM.isNightMode))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 8) {
                    Text(adhan)
                        .font(.system(size: 17))
                        .foregroundColor(Color.primaryText(themeVM.isNightMode))

                    Text("🔔")
                }
                .frame(maxWidth: .infinity, alignment: .center)

                Text(iqamah)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.green)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 22)

            if showDivider {
                Rectangle()
                    .fill(themeVM.isNightMode ? Color.white.opacity(0.08) : Color.black.opacity(0.08))
                    .frame(height: 1)
            }
        }
    }
}
