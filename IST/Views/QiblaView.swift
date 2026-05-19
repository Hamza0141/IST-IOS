//
//  QiblaView.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import SwiftUI
import CoreLocation
import UIKit

struct QiblaView: View {
    @StateObject private var locationManager = QiblaLocationManager()
    @StateObject private var viewModel = QiblaViewModel()
    @EnvironmentObject var themeVM: ThemeViewModel

    @State private var kaabaPulse = false

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    qiblaHeader
                    dividerLine
                    compassCard
                    infoCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .background(appBackground)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            locationManager.requestPermission()
            locationManager.start()
        }
        .onDisappear {
            locationManager.stop()
        }
        .onChange(of: locationManager.currentLocation) { _, _ in
            viewModel.update(
                location: locationManager.currentLocation,
                heading: locationManager.heading
            )
        }
        .onChange(of: locationManager.heading) { _, _ in
            viewModel.update(
                location: locationManager.currentLocation,
                heading: locationManager.heading
            )
        }
    }

    private var qiblaHeader: some View {
        HStack(spacing: 12) {
            Image("app_logo")
                .resizable()
                .scaledToFit()
                .frame(width: 72, height: 46)

            VStack(alignment: .leading, spacing: 4) {
                Text("Qibla")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color.primaryText(themeVM.isNightMode))

                Text("Find the direction of the Kaaba")
                    .font(.system(size: 15))
                    .foregroundColor(Color.secondaryText(themeVM.isNightMode))
            }

            Spacer()
        }
    }

    private var dividerLine: some View {
        Rectangle()
            .fill(Color.borderColor(themeVM.isNightMode))
            .frame(height: 1)
    }

    private var kaabaImage: some View {
        Group {
            if let path = Bundle.main.path(forResource: "kaaba2", ofType: "png"),
               let uiImage = UIImage(contentsOfFile: path) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                Text("🕋")
                    .font(.system(size: 34))
            }
        }
    }

    private var compassCard: some View {
        let isAligned = viewModel.statusText.lowercased().contains("aligned")

        return VStack(spacing: 22) {
            ZStack {
                Circle()
                    .fill(themeVM.isNightMode ? Color.white.opacity(0.055) : Color.white)
                    .frame(width: 300, height: 300)
                    .overlay(
                        Circle()
                            .stroke(
                                Color(red: 0.02, green: 0.45, blue: 0.32)
                                    .opacity(themeVM.isNightMode ? 0.95 : 1),
                                lineWidth: 3
                            )
                    )
                    .shadow(
                        color: Color.green.opacity(themeVM.isNightMode ? 0.24 : 0.15),
                        radius: 18
                    )

                kaabaImage
                    .frame(width: 32, height: 50)
                    .offset(y: -120)
                    .scaleEffect(isAligned && kaabaPulse ? 1.12 : 1.0)
                    .shadow(
                        color: Color.green.opacity(isAligned ? 0.6 : 0),
                        radius: isAligned ? 12 : 0
                    )
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                            kaabaPulse = true
                        }
                    }

                Text("S")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.primaryText(themeVM.isNightMode))
                    .offset(y: 120)

                Text("E")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.primaryText(themeVM.isNightMode))
                    .offset(x: 120)

                Text("W")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.primaryText(themeVM.isNightMode))
                    .offset(x: -120)

                CompassNeedle(rotation: viewModel.relativeRotation)

                Circle()
                    .fill(themeVM.isNightMode ? Color.white : Color.black)
                    .frame(width: 13, height: 13)
                    .overlay(
                        Circle()
                            .stroke(themeVM.isNightMode ? Color.black.opacity(0.5) : Color.white.opacity(0.7), lineWidth: 2)
                    )
            }

            Text(viewModel.statusText)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color(red: 0.02, green: 0.45, blue: 0.32))
                .shadow(
                    color: Color.green.opacity(isAligned ? 0.5 : 0),
                    radius: isAligned ? 10 : 0
                )
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1)
        )
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            infoRow(label: "Device Heading", value: "\(Int(locationManager.heading))°")
            infoRow(label: "Qibla Bearing", value: "\(Int(viewModel.qiblaBearing))°")

            if let loc = locationManager.currentLocation {
                infoRow(
                    label: "Your Location",
                    value: String(format: "%.5f, %.5f", loc.coordinate.latitude, loc.coordinate.longitude)
                )
            } else {
                infoRow(label: "Your Location", value: "--")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1)
        )
    }

    private func infoRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(Color.secondaryText(themeVM.isNightMode))

            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color.primaryText(themeVM.isNightMode))
        }
    }

    private var appBackground: some View {
        Color(themeVM.isNightMode ? .black : .systemGray6)
            .ignoresSafeArea()
    }
}

private struct CompassNeedle: View {
    let rotation: Double

    var body: some View {
        ZStack {
            Capsule()
                .fill(Color.gray)
                .frame(width: 7, height: 72)
                .offset(y: 28)

            Capsule()
                .fill(Color(red: 0.13, green: 0.78, blue: 0.33))
                .frame(width: 8, height: 92)
                .offset(y: -8)

            Triangle()
                .fill(Color(red: 0.13, green: 0.78, blue: 0.33))
                .frame(width: 36, height: 48)
                .offset(y: -58)
        }
        .rotationEffect(.degrees(rotation))
        .animation(.easeInOut(duration: 0.2), value: rotation)
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    NavigationStack {
        QiblaView()
            .environmentObject(ThemeViewModel())
    }
}
