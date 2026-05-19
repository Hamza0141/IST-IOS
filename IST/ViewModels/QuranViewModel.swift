//
//  QuranViewModel.swift
//  IST
//
//  Created by hamzamac on 4/22/26.
//

import Foundation
import Combine

@MainActor
final class QuranViewModel: ObservableObject {
    @Published var surahs: [QuranSurah] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText: String = ""

    private var allSurahs: [QuranSurah] = []

    func loadQuran() {
        isLoading = true
        errorMessage = nil

        do {
            let quran = try QuranLoader.shared.loadQuran()
            allSurahs = quran.surahs
            surahs = quran.surahs
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func filterSurahs() {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !query.isEmpty else {
            surahs = allSurahs
            return
        }

        surahs = allSurahs.filter { surah in
            surah.name.lowercased().contains(query) ||
            surah.englishName.lowercased().contains(query) ||
            surah.englishNameTranslation.lowercased().contains(query) ||
            "\(surah.number)".contains(query)
        }
    }
}
