//
//  AdhanAudioManager.swift
//  IST
//

import Foundation
import AVFoundation
import Combine

@MainActor
final class AdhanAudioManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    static let shared = AdhanAudioManager()

    @Published var isPlaying: Bool = false
    @Published var currentPrayer: PrayerName?

    private var player: AVAudioPlayer?

    private override init() {
        super.init()
        configureAudioSession()
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()

            try session.setCategory(
                .playback,
                mode: .default,
                options: [.duckOthers]
            )

            try session.setActive(true)

           
        } catch {
           
        }
    }

    func playAdhan(for prayer: PrayerName) {
        configureAudioSession()
        stop()

        let fileName = prayer == .fajr ? "adhan_fajr" : "adhan"

        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3")
            ?? Bundle.main.url(forResource: "adhan", withExtension: "mp3")
        else {
           
            return
        }

        do {
            let newPlayer = try AVAudioPlayer(contentsOf: url)
            newPlayer.delegate = self
            newPlayer.numberOfLoops = 0
            newPlayer.volume = 1.0
            newPlayer.prepareToPlay()

            player = newPlayer

            let didPlay = newPlayer.play()

            if didPlay {
                currentPrayer = prayer
                isPlaying = true
                
            } else {
               
            }
        } catch {
           
        }
    }

    func stop() {
        if let player, player.isPlaying {
            player.stop()
        }

        player = nil
        isPlaying = false
        currentPrayer = nil
    }

    nonisolated func audioPlayerDidFinishPlaying(
        _ player: AVAudioPlayer,
        successfully flag: Bool
    ) {
        Task { @MainActor in
            self.isPlaying = false
            self.currentPrayer = nil
            self.player = nil

            
        }
    }
}
