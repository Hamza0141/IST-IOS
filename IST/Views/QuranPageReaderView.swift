import SwiftUI

struct QuranPageReaderView: View {
    let quranData: QuranData

    @Binding var currentPage: Int
    @Binding var currentPageSurahNumber: Int?
    @Binding var currentPageAyahNumber: Int?

    let showTranslation: Bool
    let arabicFontSize: CGFloat
    let translationFontSize: CGFloat

    @EnvironmentObject var themeVM: ThemeViewModel

    var body: some View {
        TabView(selection: $currentPage) {
            ForEach(groupedPages, id: \.page) { pageGroup in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 8) {
                        pageTopInfo(pageGroup)

                        VStack(spacing: 10) {
                            ForEach(pageGroup.sections) { section in
                                if section.startsSurah {
                                    surahBanner(section)

                                    if section.shouldShowBismillah {
                                        bismillahLine
                                    }
                                }

                                arabicSection(section)

                                if showTranslation {
                                    translationSection(section)
                                }
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 14)
                        .frame(maxWidth: .infinity)
                        .background(pageBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 24)
                }
                .tag(pageGroup.page)
                .onAppear {
                    currentPageSurahNumber = pageGroup.firstSurahNumber
                    currentPageAyahNumber = pageGroup.firstAyahNumber
                }
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
    }

    private func pageTopInfo(_ pageGroup: QuranPageGroup) -> some View {
        HStack {
            Text(pageGroup.surahNames)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.green)
                .lineLimit(1)

            Spacer()

            Text("Page \(pageGroup.page)")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color.secondaryText(themeVM.isNightMode))
        }
        .padding(.horizontal, 12)
    }

    private var pageBackground: Color {
        themeVM.isNightMode
        ? Color.white.opacity(0.06)
        : Color(red: 0.98, green: 0.97, blue: 0.90)
    }

    private func surahBanner(_ section: QuranPageSection) -> some View {
        HStack(spacing: 0) {
            decorativeSide

            Text(section.surahArabicName)
                .font(.custom("AmiriQuran-Regular", size: arabicFontSize + 3))
                .foregroundColor(Color.primaryText(themeVM.isNightMode))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)

            decorativeSide
        }
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(themeVM.isNightMode ? Color.white.opacity(0.05) : Color.green.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.green.opacity(0.45), lineWidth: 1)
        )
        .padding(.vertical, 4)
    }

    private var decorativeSide: some View {
        Rectangle()
            .fill(Color.green.opacity(0.25))
            .frame(width: 52, height: 28)
            .overlay(
                Image(systemName: "sparkle")
                    .font(.system(size: 12))
                    .foregroundColor(.green.opacity(0.8))
            )
    }

    private var bismillahLine: some View {
        Text("بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ")
            .font(.custom("AmiriQuran-Regular", size: arabicFontSize + 2))
            .foregroundColor(Color.primaryText(themeVM.isNightMode))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
    }

    private func arabicSection(_ section: QuranPageSection) -> some View {
        renderedArabicSection(section)
            .foregroundColor(Color.primaryText(themeVM.isNightMode))
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .lineSpacing(arabicFontSize * 0.30)
            .fixedSize(horizontal: false, vertical: true)
            .environment(\.layoutDirection, .leftToRight)
            .padding(.vertical, 4)
            .textSelection(.disabled)
    }

    private func renderedArabicSection(_ section: QuranPageSection) -> Text {
        var result = Text("")

        for ayah in section.ayahs {
            let cleanArabic = ayah.arabicText
                .replacingOccurrences(of: "۩", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)

            var ayahText = Text(cleanArabic)
                .font(.custom("AmiriQuran-Regular", size: arabicFontSize))

            if ayah.hasSajda {
                ayahText = ayahText + Text("  ۩")
                    .font(.system(size: arabicFontSize * 0.85))
                    .foregroundColor(.green)
            }

            ayahText = ayahText + Text("  ۝\(toArabicDigits(ayah.ayahNumber))  ")
                .font(.custom("AmiriQuran-Regular", size: arabicFontSize * 0.82))

            result = result + ayahText
        }

        return result
    }

    private func translationSection(_ section: QuranPageSection) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(section.ayahs) { ayah in
                Text("Ayah \(ayah.ayahNumber): \(ayah.englishTranslation)")
                    .font(.system(size: translationFontSize))
                    .foregroundColor(Color.secondaryText(themeVM.isNightMode))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 4)
    }

    private var groupedPages: [QuranPageGroup] {
        let allAyahs = quranData.surahs.flatMap { surah in
            surah.ayahs.map { ayah in
                QuranFlatAyah(
                    surahNumber: surah.number,
                    surahArabicName: surah.name,
                    surahEnglishName: surah.englishName,
                    ayahNumber: ayah.numberInSurah,
                    arabicText: ayah.arabicText,
                    englishTranslation: ayah.englishTranslation,
                    page: ayah.page ?? 0,
                    hasSajda: ayah.arabicText.contains("۩")
                )
            }
        }
        .filter { $0.page > 0 }

        let grouped = Dictionary(grouping: allAyahs) { $0.page }

        return grouped.keys.sorted(by: >).map { page in
            let ayahs = (grouped[page] ?? [])
                .sorted {
                    if $0.surahNumber == $1.surahNumber {
                        return $0.ayahNumber < $1.ayahNumber
                    }
                    return $0.surahNumber < $1.surahNumber
                }

            var sections: [QuranPageSection] = []
            var currentSurah: Int?

            for ayah in ayahs {
                let startsSurah = ayah.ayahNumber == 1
                var arabic = ayah.arabicText

                if startsSurah && ayah.surahNumber != 1 && ayah.surahNumber != 9 {
                    arabic = stripLeadingBismillah(from: arabic)
                }

                let cleanAyah = QuranFlatAyah(
                    surahNumber: ayah.surahNumber,
                    surahArabicName: ayah.surahArabicName,
                    surahEnglishName: ayah.surahEnglishName,
                    ayahNumber: ayah.ayahNumber,
                    arabicText: arabic,
                    englishTranslation: ayah.englishTranslation,
                    page: ayah.page,
                    hasSajda: ayah.hasSajda
                )

                if currentSurah != ayah.surahNumber || startsSurah {
                    sections.append(
                        QuranPageSection(
                            surahNumber: ayah.surahNumber,
                            surahArabicName: ayah.surahArabicName,
                            surahEnglishName: ayah.surahEnglishName,
                            startsSurah: startsSurah,
                            shouldShowBismillah: startsSurah && ayah.surahNumber != 1 && ayah.surahNumber != 9,
                            ayahs: [cleanAyah]
                        )
                    )

                    currentSurah = ayah.surahNumber
                } else {
                    sections[sections.count - 1].ayahs.append(cleanAyah)
                }
            }

            let surahNames = uniqueSurahNames(from: ayahs)

            return QuranPageGroup(
                page: page,
                surahNames: surahNames,
                firstSurahNumber: ayahs.first?.surahNumber,
                firstAyahNumber: ayahs.first?.ayahNumber,
                sections: sections
            )
        }
    }

    private func uniqueSurahNames(from ayahs: [QuranFlatAyah]) -> String {
        var seen: Set<Int> = []
        var names: [String] = []

        for ayah in ayahs {
            if !seen.contains(ayah.surahNumber) {
                seen.insert(ayah.surahNumber)
                names.append(ayah.surahEnglishName)
            }
        }

        return names.joined(separator: " / ")
    }

    private func stripLeadingBismillah(from text: String) -> String {
        var normalized = text.trimmingCharacters(in: .whitespacesAndNewlines)

        let variants = [
            "بِّسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ",
            "بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ",
            "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ",
            "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ",
            "بسم الله الرحمن الرحيم"
        ]

        for variant in variants {
            if normalized.hasPrefix(variant) {
                normalized = normalized
                    .replacingOccurrences(of: variant, with: "", options: [.anchored])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                break
            }
        }

        return normalized
    }

    private func toArabicDigits(_ number: Int) -> String {
        let western = String(number)
        let arabicDigits: [Character: Character] = [
            "0": "٠", "1": "١", "2": "٢", "3": "٣", "4": "٤",
            "5": "٥", "6": "٦", "7": "٧", "8": "٨", "9": "٩"
        ]

        return String(western.map { arabicDigits[$0] ?? $0 })
    }
}

private struct QuranPageGroup {
    let page: Int
    let surahNames: String
    let firstSurahNumber: Int?
    let firstAyahNumber: Int?
    let sections: [QuranPageSection]
}

private struct QuranPageSection: Identifiable {
    let id = UUID()
    let surahNumber: Int
    let surahArabicName: String
    let surahEnglishName: String
    let startsSurah: Bool
    let shouldShowBismillah: Bool
    var ayahs: [QuranFlatAyah]
}

private struct QuranFlatAyah: Identifiable {
    var id: String { "\(surahNumber)-\(ayahNumber)" }

    let surahNumber: Int
    let surahArabicName: String
    let surahEnglishName: String
    let ayahNumber: Int
    let arabicText: String
    let englishTranslation: String
    let page: Int
    let hasSajda: Bool
}
