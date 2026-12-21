//
//  SoundPlayer.swift
//  Whims
//
//  Created by Justin Mason on 3/25/26.
//


import AVFoundation

class SoundPlayer {
    static let shared = SoundPlayer()
    private var player: AVAudioPlayer?

    func playComplete() {
        guard let url = Bundle.main.url(forResource: "complete", withExtension: "mp3") else { return }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
        } catch {
            print("Could not play sound: \(error)")
        }
    }
}