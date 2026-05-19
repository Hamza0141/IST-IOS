//
//  SurahListView.swift
//  IST
//
//  Created by hamzamac on 4/23/26.
//

import SwiftUI

struct SurahListView: View {
    @StateObject private var viewModel = QuranViewModel()
    @EnvironmentObject var themeVM: ThemeViewModel

    let startAtSurahNumber: Int?

    init(startAtSurahNumber: Int? = nil) {
        self.startAtSurahNumber = startAtSurahNumber
    }

    var body: some View {
        VStack(spacing: 12) {
            searchBar

            if viewModel.isLoading {
                Spacer()
                ProgressView("Loading Quran...")
                Spacer()
            } else if let error = viewModel.errorMessage {
                Spacer()
                Text(error)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
                Spacer()
            } else {
                List(viewModel.surahs) { surah in
                    NavigationLink(destination: SurahReaderView(surah: surah)) {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(themeVM.isNightMode ? Color.white.opacity(0.08) : Color.green.opacity(0.12))
                                    .frame(width: 42, height: 42)

                                Text("\(surah.number)")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.green)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(surah.englishName)
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(Color.primaryText(themeVM.isNightMode))

                                Text("\(surah.revelationType) • \(surah.numberOfAyahs) Ayahs")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color.secondaryText(themeVM.isNightMode))
                            }

                            Spacer()

                            Text(surah.name)
                                .font(.custom("AmiriQuran-Regular", size: 22))
                                .foregroundColor(Color.primaryText(themeVM.isNightMode))
                        }
                        .padding(.vertical, 8)
                    }
                    .listRowBackground(Color.cardBackground(themeVM.isNightMode))
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .background(
            Color(themeVM.isNightMode ? .black : .systemGray6)
                .ignoresSafeArea()
        )
        .navigationTitle("Surah List")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.loadQuran()
        }
        .onChange(of: viewModel.searchText) { _ in
            viewModel.filterSurahs()
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)

            TextField("Search surah", text: $viewModel.searchText)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
        }
        .padding()
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.borderColor(themeVM.isNightMode), lineWidth: 1)
        )
    }
}

#Preview {
    NavigationStack {
        SurahListView()
            .environmentObject(ThemeViewModel())
    }
}
