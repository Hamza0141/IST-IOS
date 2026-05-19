//
//  QuranLoader.swift
//  IST
//
//  Created by hamzamac on 4/22/26.
//

import Foundation

enum QuranLoaderError: LocalizedError {
    case fileNotFound

    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "quran-mergedSecond.json was not found in the app bundle."
        }
    }
}

final class QuranLoader {
    static let shared = QuranLoader()

    private var cachedQuran: QuranData?

    private init() {}

    func loadQuran() throws -> QuranData {
        if let cachedQuran {
            return cachedQuran
        }

        guard let url = Bundle.main.url(
            forResource: "quran-mergedSecond",
            withExtension: "json"
        ) else {
            throw QuranLoaderError.fileNotFound
        }

        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()

        do {
            let quran = try decoder.decode(QuranData.self, from: data)
            cachedQuran = quran
            return quran
        } catch let decodingError as DecodingError {
            switch decodingError {
            case .typeMismatch(let type, let context):
                print("❌ Type mismatch:", type)
                print("Path:", context.codingPath.map { $0.stringValue }.joined(separator: " → "))
                print("Debug:", context.debugDescription)

            case .valueNotFound(let type, let context):
                print("❌ Value not found:", type)
                print("Path:", context.codingPath.map { $0.stringValue }.joined(separator: " → "))
                print("Debug:", context.debugDescription)

            case .keyNotFound(let key, let context):
                print("❌ Key not found:", key.stringValue)
                print("Path:", context.codingPath.map { $0.stringValue }.joined(separator: " → "))
                print("Debug:", context.debugDescription)

            case .dataCorrupted(let context):
                print("❌ Data corrupted")
                print("Path:", context.codingPath.map { $0.stringValue }.joined(separator: " → "))
                print("Debug:", context.debugDescription)

            @unknown default:
                print("❌ Unknown decoding error:", decodingError)
            }

            throw decodingError
        } catch {
            print("❌ Quran loading error:", error.localizedDescription)
            throw error
        }
    }
}
