//
//  QuranHomeView.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import SwiftUI

struct QuranHomeView: View {
    @EnvironmentObject var themeVM: ThemeViewModel
    @State private var lastRead: LastReadPosition?
    @State private var bookmarkCount = 0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Al-Quran")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.green)

                    Text("Read the Quran offline with Arabic text and English translation.")
                        .font(.system(size: 18))
                        .foregroundColor(Color.secondaryText(themeVM.isNightMode))
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: 18) {
                    NavigationLink(destination: SurahListView()) {
                        QuranActionCard(
                            title: "Surah List",
                            subtitle: "Browse all 114 surahs and start reading.",
                            highlighted: false
                        )
                    }
                    .buttonStyle(.plain)

                    if let lastRead {
                        NavigationLink(
                            destination: QuranReaderLoaderView(
                                surahNumber: lastRead.surahNumber,
                                targetAyahNumber: lastRead.ayahNumber
                            )
                        ) {
                            QuranActionCard(
                                title: "Continue Reading",
                                subtitle: "Surah \(lastRead.surahNumber) • Ayah \(lastRead.ayahNumber)",
                                highlighted: true
                            )
                        }
                        .buttonStyle(.plain)
                    } else {
                        QuranActionCard(
                            title: "Continue Reading",
                            subtitle: "No reading position saved yet.",
                            highlighted: false
                        )
                    }

                    NavigationLink(destination: QuranBookmarksView()) {
                        QuranActionCard(
                            title: "Bookmarks",
                            subtitle: bookmarkCount > 0 ? "\(bookmarkCount) saved bookmark\(bookmarkCount > 1 ? "s" : "")" : "No bookmarks yet",
                            highlighted: bookmarkCount > 0
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink(
                        destination: QuranReaderLoaderView(
                            surahNumber: 1,
                            targetAyahNumber: nil
                        )
                    ) {
                        QuranActionCard(
                            title: "Start Reading",
                            subtitle: "Open from Surah Al-Faatiha.",
                            highlighted: false
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 30)
        }
        .background(
            Color(themeVM.isNightMode ? .black : .systemGray6)
                .ignoresSafeArea()
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppHeader(
                    title: "Islamic Society of Tulsa",
                    subtitle: "Quran"
                )
            }
        }
        .onAppear {
            refreshReadingState()
        }
    }

    private func refreshReadingState() {
        lastRead = QuranReadingStorage.shared.getLastRead()
        bookmarkCount = QuranReadingStorage.shared.getBookmarks().count
    }
}

private struct QuranActionCard: View {
    let title: String
    let subtitle: String
    let highlighted: Bool

    @EnvironmentObject var themeVM: ThemeViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color.primaryText(themeVM.isNightMode))

            Text(subtitle)
                .font(.system(size: 16))
                .foregroundColor(Color.secondaryText(themeVM.isNightMode))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(22)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(highlighted ? Color.green : Color.borderColor(themeVM.isNightMode), lineWidth: highlighted ? 2 : 1)
        )
    }
}

#Preview {
    NavigationStack {
        QuranHomeView()
            .environmentObject(ThemeViewModel())
    }
}
