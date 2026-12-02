import Foundation
import AVFoundation

/// Tilawat aur Adhan chalane ke liye chhota sa audio player
final class AudioPlayer: NSObject, ObservableObject {
    @Published var currentGlobal: Int = -1
    @Published var isPlaying: Bool = false
    @Published var adhanPlaying: Bool = false

    private var player: AVPlayer?
    private var queue: [Int] = []
    private var endObserver: NSObjectProtocol?

    override init() {
        super.init()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
    }

    func playAyah(global: Int) {
        queue = []
        play(global: global)
    }

    func playSurah(globals: [Int], startAt index: Int = 0) {
        guard index < globals.count else { return }
        queue = Array(globals.dropFirst(index + 1))
        play(global: globals[index])
    }

    private func play(global: Int) {
        guard let url = APIService.ayahAudioURL(global: global) else { return }
        stopObserver()
        let item = AVPlayerItem(url: url)
        if player == nil {
            player = AVPlayer(playerItem: item)
        } else {
            player?.replaceCurrentItem(with: item)
        }
        currentGlobal = global
        isPlaying = true
        adhanPlaying = false
        player?.play()
        endObserver = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main) { [weak self] _ in
            guard let self = self else { return }
            if let next = self.queue.first {
                self.queue.removeFirst()
                self.play(global: next)
            } else {
                self.isPlaying = false
                self.currentGlobal = -1
            }
        }
    }

    func toggle() {
        guard let player = player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func stop() {
        player?.pause()
        isPlaying = false
        adhanPlaying = false
        currentGlobal = -1
        queue = []
        stopObserver()
    }

    func playAdhan() {
        stopObserver()
        queue = []
        currentGlobal = -1
        let choice = UserDefaults.standard.string(forKey: "adhanChoice") ?? "meri-azan"
        let resource = (choice == "adhan-full") ? "adhan" : "meri-azan"
        if let url = Bundle.main.url(forResource: resource, withExtension: "mp3") ?? Bundle.main.url(forResource: "adhan", withExtension: "mp3") {
            let item = AVPlayerItem(url: url)
            if player == nil {
                player = AVPlayer(playerItem: item)
            } else {
                player?.replaceCurrentItem(with: item)
            }
            adhanPlaying = true
            isPlaying = true
            player?.play()
            endObserver = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main) { [weak self] _ in
                self?.adhanPlaying = false
                self?.isPlaying = false
            }
        }
    }

    private func stopObserver() {
        if let observer = endObserver {
            NotificationCenter.default.removeObserver(observer)
            endObserver = nil
        }
    }
}
