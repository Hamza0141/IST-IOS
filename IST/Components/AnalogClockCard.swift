//
//  AnalogClockCard.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import SwiftUI
import Combine

struct AnalogClockCard: View {
    let currentTimeText: String
    let meridiemText: String
    let hijriText: String
    let gregorianText: String
    let nextPrayerName: String
    let nextPrayerCountdown: String

    @EnvironmentObject var themeVM: ThemeViewModel
    @State private var now = Date()

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(clockFaceColor)
                    .frame(width: 250, height: 250)
                    .overlay(
                        Circle()
                            .stroke(clockBorderColor, lineWidth: 5)
                    )

                ClockMarkersView()
                ClockHandsView(date: now)

                Image("app_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 62, height: 62)
                    .padding(10)
                    .background(Circle().fill(clockCenterBackground))
            }

            VStack(spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(currentTimeText)
                        .font(.system(size: 26, weight: .bold))

                    Text(meridiemText)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.green)
                }

                Text(hijriText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(secondaryTextColor)

                Text(gregorianText)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(secondaryTextColor)
            }

            VStack(spacing: 4) {
                Text("Next Prayer")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(secondaryTextColor)

                Text(nextPrayerName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.green)

                Text(nextPrayerCountdown)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.green)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1)
        )
        .onReceive(timer) { value in
            now = value
        }
    }

    private var clockFaceColor: Color {
        themeVM.isNightMode ? Color.white.opacity(0.08) : Color(red: 0.97, green: 0.97, blue: 0.95)
    }

    private var clockBorderColor: Color {
        themeVM.isNightMode ? Color.white.opacity(0.15) : Color(red: 0.84, green: 0.85, blue: 0.88)
    }

    private var clockCenterBackground: Color {
        themeVM.isNightMode ? Color.black.opacity(0.2) : Color.white.opacity(0.85)
    }

    private var secondaryTextColor: Color {
        Color.secondaryText(themeVM.isNightMode)
    }
}

private struct ClockMarkersView: View {
    var body: some View {
        ZStack {
            ForEach(0..<12, id: \.self) { index in
                Circle()
                    .fill(Color(red: 0.56, green: 0.62, blue: 0.72))
                    .frame(width: index % 3 == 0 ? 18 : 10, height: index % 3 == 0 ? 18 : 10)
                    .offset(y: -115)
                    .rotationEffect(.degrees(Double(index) * 30))
            }
        }
    }
}

private struct ClockHandsView: View {
    let date: Date

    var body: some View {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        let second = calendar.component(.second, from: date)

        let hourAngle = Double(hour % 12) * 30 + Double(minute) * 0.5
        let minuteAngle = Double(minute) * 6
        let secondAngle = Double(second) * 6

        return ZStack {
            Capsule()
                .fill(Color(red: 0.43, green: 0.49, blue: 0.60))
                .frame(width: 10, height: 80)
                .offset(y: -40)
                .rotationEffect(.degrees(hourAngle))

            Capsule()
                .fill(Color(red: 0.10, green: 0.15, blue: 0.28))
                .frame(width: 12, height: 105)
                .offset(y: -52)
                .rotationEffect(.degrees(minuteAngle))

            Capsule()
                .fill(Color.red)
                .frame(width: 3, height: 82)
                .offset(y: -41)
                .rotationEffect(.degrees(secondAngle))
        }
    }
}
