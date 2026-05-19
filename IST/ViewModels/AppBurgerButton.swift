//
//  AppBurgerButton.swift
//  IST
//
//  Created by hamzamac on 5/4/26.
//

import SwiftUI

struct AppBurgerButton: View {
    @Binding var showMenu: Bool
    @EnvironmentObject var themeVM: ThemeViewModel

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                showMenu.toggle()
            }
        } label: {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color.primaryText(themeVM.isNightMode))
                .frame(width: 52, height: 52)
                .background(Color.cardBackground(themeVM.isNightMode).opacity(0.82))
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1)
                )
        }
    }
}

struct AppBurgerMenuOverlay: View {
    @Binding var showMenu: Bool
    @Binding var selectedTab: AppTab
    @EnvironmentObject var themeVM: ThemeViewModel
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack {
            HStack {
                Spacer()

                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Menu")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(Color.primaryText(themeVM.isNightMode))

                        Spacer()

                        Button {
                            withAnimation {
                                showMenu = false
                            }
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color.primaryText(themeVM.isNightMode))
                        }
                    }

                    Divider()

                    menuButton("Home", icon: "house.fill", tab: .home)
                    menuButton("Qibla", icon: "location.north.line.fill", tab: .qibla)
                    menuButton("Quran", icon: "book.closed.fill", tab: .quran)

                    Button {
                        showMenu = false

                        if let url = URL(string: "https://istulsa.org/donations/donate-mohid") {
                            openURL(url)
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "heart.fill")

                            Text("Donate")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.green)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.top, 6)
                }
                .padding(18)
                .frame(width: 230)
                .background(Color.cardBackground(themeVM.isNightMode).opacity(0.96))
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(radius: 16)
                .padding(.trailing, 16)
                .padding(.top, 62)
            }

            Spacer()
        }
        .background(
            Color.black.opacity(0.001)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        showMenu = false
                    }
                }
        )
    }

    private func menuButton(_ title: String, icon: String, tab: AppTab) -> some View {
        Button {
            selectedTab = tab

            withAnimation {
                showMenu = false
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .frame(width: 22)

                Text(title)
                    .fontWeight(.semibold)

                Spacer()
            }
            .foregroundColor(Color.primaryText(themeVM.isNightMode))
            .padding(.vertical, 10)
        }
    }
}
