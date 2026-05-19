//
//  QuranModels.swift
//  IST
//
//  Created by hamzamac on 4/22/26.
//
import Foundation

struct QuranData: Decodable {
    let meta: QuranMeta
    let surahs: [QuranSurah]
}

struct QuranMeta: Decodable {
    let surahCount: Int
    let ayahCount: Int
    let pageCount: Int
}

struct QuranSurah: Decodable, Identifiable {
    let number: Int
    let name: String
    let englishName: String
    let englishNameTranslation: String
    let revelationType: String
    let numberOfAyahs: Int
    let ayahs: [QuranAyah]

    var id: Int { number }
}

struct QuranAyah: Decodable, Identifiable {
    let number: Int
    let numberInSurah: Int
    let arabicText: String
    let englishTranslation: String
    let juz: Int?
    let manzil: Int?
    let page: Int?
    let ruku: Int?
    let hizbQuarter: Int?
    let sajda: SajdaValue?

    var id: Int { number }
}

enum SajdaValue: Decodable {
    case bool(Bool)
    case object(SajdaObject)

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()

        if let boolValue = try? container.decode(Bool.self) {
            self = .bool(boolValue)
            return
        }

        if let objectValue = try? container.decode(SajdaObject.self) {
            self = .object(objectValue)
            return
        }

        throw DecodingError.typeMismatch(
            SajdaValue.self,
            .init(codingPath: decoder.codingPath, debugDescription: "Unsupported sajda format")
        )
    }
}

struct SajdaObject: Decodable {
    let id: Int?
    let recommended: Bool?
    let obligatory: Bool?
}
