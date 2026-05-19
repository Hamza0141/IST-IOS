//
//  QuranReadingStorage.swift
//  IST
//
//  Created by hamzamac on 4/27/26.
//

import Foundation

struct LastReadPosition: Codable {
    let surahNumber: Int
    let ayahNumber: Int
    let updatedAt: Date
}

struct QuranBookmark: Codable, Identifiable, Equatable {
    var id: String { "\(surahNumber):\(ayahNumber)" }

    let surahNumber: Int
    let surahName: String
    let surahArabicName: String
    let ayahNumber: Int
    let arabicText: String
    let englishTranslation: String
    let createdAt: Date
}

final class QuranReadingStorage {
    static let shared = QuranReadingStorage()

    private let lastReadKey = "quran_last_read"
    private let bookmarksKey = "quran_bookmarks"
    private let lastPageKey = "quran_last_page"

    private init() {}

    func saveLastRead(surahNumber: Int, ayahNumber: Int) {
        let position = LastReadPosition(
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            updatedAt: Date()
        )

        if let data = try? JSONEncoder().encode(position) {
            UserDefaults.standard.set(data, forKey: lastReadKey)
        }
    }

    func getLastRead() -> LastReadPosition? {
        guard let data = UserDefaults.standard.data(forKey: lastReadKey) else {
            return nil
        }

        return try? JSONDecoder().decode(LastReadPosition.self, from: data)
    }

    func saveLastPage(_ page: Int) {
        UserDefaults.standard.set(page, forKey: lastPageKey)
    }

    func getLastPage() -> Int? {
        let page = UserDefaults.standard.integer(forKey: lastPageKey)
        return page > 0 ? page : nil
    }

    func getBookmarks() -> [QuranBookmark] {
        guard let data = UserDefaults.standard.data(forKey: bookmarksKey) else {
            return []
        }

        return (try? JSONDecoder().decode([QuranBookmark].self, from: data)) ?? []
    }

    func toggleBookmark(_ bookmark: QuranBookmark) -> [QuranBookmark] {
        var bookmarks = getBookmarks()

        if let index = bookmarks.firstIndex(where: {
            $0.surahNumber == bookmark.surahNumber &&
            $0.ayahNumber == bookmark.ayahNumber
        }) {
            bookmarks.remove(at: index)
        } else {
            bookmarks.append(bookmark)
        }

        if let data = try? JSONEncoder().encode(bookmarks) {
            UserDefaults.standard.set(data, forKey: bookmarksKey)
        }

        return bookmarks
    }
}
