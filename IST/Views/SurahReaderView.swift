import SwiftUI

private enum QuranReaderMode {
    case scroll
    case page
}

private struct QuranReaderRoute: Identifiable, Hashable {
    let id = UUID()
    let surahNumber: Int
    let ayahNumber: Int
}

struct SurahReaderView: View {
    let surah: QuranSurah
    let initialHighlightedAyah: Int?

    @EnvironmentObject var themeVM: ThemeViewModel

    @State private var showTranslation = false
    @State private var arabicFontSize: CGFloat = QuranReaderPreferences.shared.getArabicFontSize()
    @State private var translationFontSize: CGFloat = 14

    @State private var bookmarks: [QuranBookmark] = []
    @State private var highlightedAyah: Int?
    @State private var canSaveLastRead = false
    @State private var currentVisibleAyah: Int?
    @State private var didHandleInitialScroll = false
    @State private var scrollReaderID = UUID()

    @State private var readerMode: QuranReaderMode = .scroll
    @State private var quranData: QuranData?
    @State private var currentPage: Int = 1
    @State private var currentPageSurahNumber: Int?
    @State private var currentPageAyahNumber: Int?

    @State private var showPageJump = false
    @State private var pageInput = ""
    @State private var pendingScrollAyah: Int?
    @State private var readerRoute: QuranReaderRoute?

    private let bismillahText = "بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ"

    init(surah: QuranSurah, initialHighlightedAyah: Int? = nil) {
        self.surah = surah
        self.initialHighlightedAyah = initialHighlightedAyah
    }

    var body: some View {
        VStack(spacing: 10) {
            headerCard
                .padding(.horizontal, 12)
                .padding(.top, 8)

            if readerMode == .scroll {
                scrollReader
                    .id(scrollReaderID)
            } else if let quranData {
                QuranPageReaderView(
                    quranData: quranData,
                    currentPage: $currentPage,
                    currentPageSurahNumber: $currentPageSurahNumber,
                    currentPageAyahNumber: $currentPageAyahNumber,
                    showTranslation: showTranslation,
                    arabicFontSize: effectiveArabicFontSize,
                    translationFontSize: translationFontSize
                )
                .environmentObject(themeVM)
                .onChange(of: currentPage) { newPage in
                    QuranReadingStorage.shared.saveLastPage(newPage)
                }
            } else {
                ProgressView("Loading page reader...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(appBackground)
        .navigationTitle("Read Quran")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $readerRoute) { route in
            QuranReaderLoaderView(
                surahNumber: route.surahNumber,
                targetAyahNumber: route.ayahNumber
            )
        }
        .sheet(isPresented: $showPageJump) {
            pageJumpSheet
        }
        .onAppear {
            bookmarks = QuranReadingStorage.shared.getBookmarks()
            loadQuranDataForPageMode()
        }
    }

    // MARK: - Scroll Reader

    private var scrollReader: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 14) {
                    if shouldShowStandaloneBismillah {
                        bismillahCard
                    }

                    ForEach(processedAyahs) { ayah in
                        ayahCard(ayah)
                            .id(ayah.numberInSurah)
                            .onAppear {
                                currentVisibleAyah = ayah.numberInSurah

                                guard canSaveLastRead else { return }

                                QuranReadingStorage.shared.saveLastRead(
                                    surahNumber: surah.number,
                                    ayahNumber: ayah.numberInSurah
                                )

                                if let page = ayah.page {
                                    currentPage = page
                                    QuranReadingStorage.shared.saveLastPage(page)
                                }
                            }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 34)
            }
            .onAppear {
                if pendingScrollAyah != nil {
                    handlePendingScroll(proxy: proxy)
                } else if !didHandleInitialScroll {
                    didHandleInitialScroll = true
                    handleInitialScroll(proxy: proxy)
                } else {
                    canSaveLastRead = true
                }
            }
            .onChange(of: pendingScrollAyah) { _ in
                if pendingScrollAyah != nil {
                    handlePendingScroll(proxy: proxy)
                }
            }
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        VStack(spacing: readerMode == .scroll ? 8 : 4) {
            if readerMode == .scroll {
                Text(surah.name)
                    .font(.custom("AmiriQuran-Regular", size: 22))
                    .foregroundColor(Color.primaryText(themeVM.isNightMode))
                    .multilineTextAlignment(.center)

                Text(surah.englishName)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.green)
            }

            HStack(spacing: 7) {
                Button {
                    showTranslation.toggle()
                } label: {
                    Text(showTranslation ? "Hide" : "Translation")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(themeVM.isNightMode ? .black : .white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(Color.green)
                        .clipShape(Capsule())
                }

                Button {
                    switchReaderMode()
                } label: {
                    Text(readerMode == .scroll ? "Page" : "Scroll")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color.primaryText(themeVM.isNightMode))
                        .frame(minWidth: 48)
                        .padding(.vertical, 8)
                        .background(Color.cardBackground(themeVM.isNightMode))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.green.opacity(0.7), lineWidth: 1))
                }

                if readerMode == .page {
                    Button {
                        pageInput = "\(currentPage)"
                        showPageJump = true
                    } label: {
                        Text("P \(currentPage)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.green)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 8)
                            .background(Color.cardBackground(themeVM.isNightMode))
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Color.green.opacity(0.7), lineWidth: 1))
                    }
                }

                Button {
                    arabicFontSize = max(18, arabicFontSize - 2)
                    QuranReaderPreferences.shared.saveArabicFontSize(arabicFontSize)
                } label: {
                    Text("A−")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Color.primaryText(themeVM.isNightMode))
                        .frame(minWidth: 36)
                        .padding(.vertical, 8)
                        .background(Color.cardBackground(themeVM.isNightMode))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1))
                }

                Button {
                    arabicFontSize = min(34, arabicFontSize + 2)
                    QuranReaderPreferences.shared.saveArabicFontSize(arabicFontSize)
                } label: {
                    Text("A+")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Color.primaryText(themeVM.isNightMode))
                        .frame(minWidth: 36)
                        .padding(.vertical, 8)
                        .background(Color.cardBackground(themeVM.isNightMode))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1))
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(readerMode == .scroll ? 12 : 8)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1)
        )
    }

    // MARK: - Page Jump

    private var pageJumpSheet: some View {
        VStack(spacing: 16) {
            Text("Go to Quran Page")
                .font(.system(size: 22, weight: .bold))

            TextField("1 - 604", text: $pageInput)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)

            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(1...604, id: \.self) { page in
                            Button {
                                currentPage = page
                                pageInput = "\(page)"
                                QuranReadingStorage.shared.saveLastPage(page)
                                showPageJump = false
                            } label: {
                                Text("\(page)")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(page == currentPage ? .white : .green)
                                    .frame(width: 48, height: 38)
                                    .background(page == currentPage ? Color.green : Color.green.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                            .id(page)
                        }
                    }
                    .padding(.horizontal)
                }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        proxy.scrollTo(currentPage, anchor: .center)
                    }
                }
            }

            HStack(spacing: 14) {
                Button("Go") {
                    if let page = Int(pageInput), page >= 1, page <= 604 {
                        currentPage = page
                        QuranReadingStorage.shared.saveLastPage(page)
                        showPageJump = false
                    }
                }
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .background(Color.green)
                .clipShape(Capsule())

                Button("Cancel") {
                    showPageJump = false
                }
                .foregroundColor(.secondary)
            }
        }
        .padding()
        .presentationDetents([.height(340)])
    }

    // MARK: - Data

    private var processedAyahs: [QuranAyahDisplay] {
        surah.ayahs.enumerated().map { index, ayah in
            var displayText = ayah.arabicText

            if index == 0 && shouldShowStandaloneBismillah {
                displayText = stripLeadingBismillah(from: ayah.arabicText)
            }

            return QuranAyahDisplay(
                id: ayah.id,
                number: ayah.number,
                numberInSurah: ayah.numberInSurah,
                arabicText: displayText,
                englishTranslation: ayah.englishTranslation,
                page: ayah.page,
                hasSajda: ayah.arabicText.contains("۩")
            )
        }
    }

    private var shouldShowStandaloneBismillah: Bool {
        surah.number != 1 && surah.number != 9
    }

    private var effectiveArabicFontSize: CGFloat {
        let width = UIScreen.main.bounds.width

        if width <= 360 {
            return max(18, arabicFontSize - 2)
        }

        if width >= 430 {
            return min(34, arabicFontSize + 1)
        }

        return arabicFontSize
    }

    private var appBackground: Color {
        themeVM.isNightMode
        ? Color(red: 0.06, green: 0.07, blue: 0.09)
        : Color(.systemGray6)
    }

    // MARK: - Bismillah

    private var bismillahCard: some View {
        Text(bismillahText)
            .font(.custom("AmiriQuran-Regular", size: effectiveArabicFontSize))
            .foregroundColor(Color.primaryText(themeVM.isNightMode))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .lineSpacing(10)
            .padding(16)
            .background(Color.cardBackground(themeVM.isNightMode))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1)
            )
    }

    // MARK: - Ayah Card

    private func ayahCard(_ ayah: QuranAyahDisplay) -> some View {
        let isBookmarked = bookmarks.contains {
            $0.surahNumber == surah.number && $0.ayahNumber == ayah.numberInSurah
        }

        let isHighlighted = highlightedAyah == ayah.numberInSurah

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button {
                    toggleBookmark(for: ayah)
                    flashAyah(ayah.numberInSurah)
                } label: {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 18))
                        .foregroundColor(isBookmarked ? .green : Color.secondaryText(themeVM.isNightMode))
                }

                Spacer()
            }

            renderedArabicAyah(ayah)
                .foregroundColor(Color.primaryText(themeVM.isNightMode))
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .lineSpacing(effectiveArabicFontSize * 0.35)
                .fixedSize(horizontal: false, vertical: true)
                .environment(\.layoutDirection, .leftToRight)
                .textSelection(.disabled)

            if showTranslation {
                Text(ayah.englishTranslation)
                    .font(.system(size: translationFontSize))
                    .foregroundColor(Color.secondaryText(themeVM.isNightMode))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    isHighlighted ? Color.green : Color.borderColor(themeVM.isNightMode),
                    lineWidth: isHighlighted ? 2 : 1
                )
        )
    }

    // MARK: - Arabic Rendering

    private func renderedArabicAyah(_ ayah: QuranAyahDisplay) -> Text {
        let fontSize = effectiveArabicFontSize

        let cleanArabic = ayah.arabicText
            .replacingOccurrences(of: "۩", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        var text = Text(cleanArabic)
            .font(.custom("AmiriQuran-Regular", size: fontSize))

        if ayah.hasSajda {
            text = text + Text("  ۩")
                .font(.system(size: fontSize * 0.85))
                .foregroundColor(.green)
        }

        text = text + Text("  ۝\(toArabicDigits(ayah.numberInSurah))")
            .font(.custom("AmiriQuran-Regular", size: fontSize * 0.82))

        return text
    }

    // MARK: - Actions

    private func switchReaderMode() {
        if readerMode == .scroll {
            if let currentVisibleAyah,
               let page = surah.ayahs.first(where: { $0.numberInSurah == currentVisibleAyah })?.page {
                currentPage = page
            } else if let page = surah.ayahs.first?.page {
                currentPage = page
            }

            QuranReadingStorage.shared.saveLastPage(currentPage)
            readerMode = .page
        } else {
            guard let targetSurah = currentPageSurahNumber,
                  let targetAyah = currentPageAyahNumber else {
                readerMode = .scroll
                return
            }

            if targetSurah == surah.number {
                pendingScrollAyah = targetAyah
                canSaveLastRead = false
                didHandleInitialScroll = true
                readerMode = .scroll

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    scrollReaderID = UUID()
                }
            } else {
                readerRoute = QuranReaderRoute(
                    surahNumber: targetSurah,
                    ayahNumber: targetAyah
                )
            }
        }
    }

    private func toggleBookmark(for ayah: QuranAyahDisplay) {
        let bookmark = QuranBookmark(
            surahNumber: surah.number,
            surahName: surah.englishName,
            surahArabicName: surah.name,
            ayahNumber: ayah.numberInSurah,
            arabicText: ayah.arabicText,
            englishTranslation: ayah.englishTranslation,
            createdAt: Date()
        )

        bookmarks = QuranReadingStorage.shared.toggleBookmark(bookmark)
    }

    private func flashAyah(_ ayahNumber: Int) {
        withAnimation {
            highlightedAyah = ayahNumber
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation {
                if highlightedAyah == ayahNumber {
                    highlightedAyah = nil
                }
            }
        }
    }

    private func scrollToAyah(_ ayahNumber: Int, proxy: ScrollViewProxy) {
        withAnimation(.easeInOut(duration: 0.45)) {
            proxy.scrollTo(ayahNumber, anchor: .top)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            withAnimation(.easeInOut(duration: 0.35)) {
                proxy.scrollTo(ayahNumber, anchor: .top)
            }
        }
    }

    private func handleInitialScroll(proxy: ScrollViewProxy) {
        guard let target = initialHighlightedAyah else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                canSaveLastRead = true
            }
            return
        }

        canSaveLastRead = false

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            scrollToAyah(target, proxy: proxy)

            highlightedAyah = target
            currentVisibleAyah = target

            if let page = surah.ayahs.first(where: { $0.numberInSurah == target })?.page {
                currentPage = page
                QuranReadingStorage.shared.saveLastPage(page)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    highlightedAyah = nil
                }

                canSaveLastRead = true
            }
        }
    }

    private func handlePendingScroll(proxy: ScrollViewProxy) {
        guard let target = pendingScrollAyah else { return }

        canSaveLastRead = false

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            scrollToAyah(target, proxy: proxy)

            highlightedAyah = target
            currentVisibleAyah = target
            pendingScrollAyah = nil

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                withAnimation {
                    highlightedAyah = nil
                }

                canSaveLastRead = true
            }
        }
    }

    private func loadQuranDataForPageMode() {
        do {
            quranData = try QuranLoader.shared.loadQuran()

            if let savedPage = QuranReadingStorage.shared.getLastPage() {
                currentPage = savedPage
            } else {
                currentPage = surah.ayahs.first?.page ?? 1
            }
        } catch {
            print("Failed to load Quran for page mode:", error.localizedDescription)
        }
    }

    // MARK: - Helpers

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

private struct QuranAyahDisplay: Identifiable {
    let id: Int
    let number: Int
    let numberInSurah: Int
    let arabicText: String
    let englishTranslation: String
    let page: Int?
    let hasSajda: Bool
}
