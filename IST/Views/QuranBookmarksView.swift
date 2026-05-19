import SwiftUI

struct QuranBookmarksView: View {
    @EnvironmentObject var themeVM: ThemeViewModel
    @State private var bookmarks: [QuranBookmark] = []

    var body: some View {
        List {
            if bookmarks.isEmpty {
                emptyState
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            } else {
                ForEach(bookmarks) { bookmark in
                    NavigationLink(
                        destination: QuranReaderLoaderView(
                            surahNumber: bookmark.surahNumber,
                            targetAyahNumber: bookmark.ayahNumber
                        )
                    ) {
                        bookmarkCard(bookmark)
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            deleteBookmark(bookmark)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(
            Color(themeVM.isNightMode ? .black : .systemGray6)
                .ignoresSafeArea()
        )
        .navigationTitle("Bookmarks")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            bookmarks = QuranReadingStorage.shared.getBookmarks()
        }
    }
    private func ayahMarker(_ number: Int) -> String {
        let num = toArabicDigits(number)
        return "۝\(num)"
    }
    
    private func bookmarkCard(_ bookmark: QuranBookmark) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(bookmark.surahName)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color.primaryText(themeVM.isNightMode))

                Spacer()

                Text("Ayah \(bookmark.ayahNumber)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.green)
            }

            Text("\(cleanBookmarkArabic(bookmark.arabicText))  \(ayahMarker(bookmark.ayahNumber))")
                .font(.custom("AmiriQuran-Regular", size: 24))
                .foregroundColor(Color.primaryText(themeVM.isNightMode))
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .environment(\.layoutDirection, .leftToRight)

            Text(bookmark.englishTranslation)
                .font(.system(size: 14))
                .foregroundColor(Color.secondaryText(themeVM.isNightMode))
                .lineLimit(2)
        }
        .padding(18)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.green.opacity(0.5), lineWidth: 1.5)
        )
        .shadow(
            color: themeVM.isNightMode ? .clear : Color.black.opacity(0.05),
            radius: 4,
            y: 2
        )
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer().frame(height: 80)

            Image(systemName: "bookmark")
                .font(.system(size: 40))
                .foregroundColor(.green.opacity(0.6))

            Text("No bookmarks yet")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color.primaryText(themeVM.isNightMode))

            Text("Tap the bookmark icon while reading to save ayahs.")
                .font(.system(size: 14))
                .foregroundColor(Color.secondaryText(themeVM.isNightMode))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
        }
        .frame(maxWidth: .infinity)
    }

    private func deleteBookmark(_ bookmark: QuranBookmark) {
        bookmarks = QuranReadingStorage.shared.toggleBookmark(bookmark)
    }

    private func cleanBookmarkArabic(_ text: String) -> String {
        text
            .replacingOccurrences(of: "۩", with: " ۩")
            .trimmingCharacters(in: .whitespacesAndNewlines)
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
