//
//  CustomBottomBar.swift
//  IST
//
//  Created by hamzamac on 4/22/26.
//

import SwiftUI

struct CustomBottomBar: View {
    @Binding var selectedTab: AppTab
    let isNightMode: Bool
    let onToggleTheme: () -> Void

    var body: some View {
        HStack {
            navItem(
                icon: "house.fill",
                title: "Home",
                isSelected: selectedTab == .home
            ) {
                selectedTab = .home
            }

            Spacer()

            navItem(
                icon: "location.north.line.fill",
                title: "Qibla",
                isSelected: selectedTab == .qibla
            ) {
                selectedTab = .qibla
            }

            Spacer()

            navItem(
                icon: "book.fill",
                title: "Quran",
                isSelected: selectedTab == .quran
            ) {
                selectedTab = .quran
            }

            Spacer()

            Button(action: onToggleTheme) {
                VStack(spacing: 6) {
                    Image(systemName: isNightMode ? "sun.max.fill" : "moon.fill")
                        .font(.system(size: 22, weight: .medium))
                    Text(isNightMode ? "Day" : "Night")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(.green)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 26)
        .padding(.top, 14)
        .padding(.bottom, 24)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.cardBackground(isNightMode))
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color.borderColor(isNightMode), lineWidth: 1)
                )
                .shadow(color: .black.opacity(isNightMode ? 0.2 : 0.06), radius: 10, x: 0, y: -2)
        )
        .padding(.horizontal, 14)
    }

    private func navItem(
        icon: String,
        title: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                Text(title)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(isSelected ? .green : Color.secondary)
            .frame(maxWidth: .infinity)
        }
    }
}
