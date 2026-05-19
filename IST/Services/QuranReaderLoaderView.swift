//
//  QuranReaderLoaderView.swift
//  IST
//
//  Created by hamzamac on 4/27/26.
//

import SwiftUI

struct QuranReaderLoaderView: View {
    let surahNumber: Int
    let targetAyahNumber: Int?

    @EnvironmentObject var themeVM: ThemeViewModel
    @State private var surah: QuranSurah?
    @State private var errorMessage: String?

    var body: some View {
        Group {
            if let surah {
                SurahReaderView(
                    surah: surah,
                    initialHighlightedAyah: targetAyahNumber
                )
            } else if let errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .padding()
            } else {
                ProgressView("Loading...")
            }
        }
        .background(
            Color(themeVM.isNightMode ? .black : .systemGray6)
                .ignoresSafeArea()
        )
        .onAppear {
            loadSurah()
        }
    }

    private func loadSurah() {
        do {
            let quran = try QuranLoader.shared.loadQuran()
            surah = quran.surahs.first { $0.number == surahNumber }
            if surah == nil {
                errorMessage = "Surah not found."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
