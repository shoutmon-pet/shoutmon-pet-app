import SwiftUI
import AVFoundation

/// 無縫循環播放待機動畫（靜音）。
/// 用 AVQueuePlayer + AVPlayerLooper，播完即刻接返開頭，唔會閃黑畫面。
struct LoopingVideoView: UIViewRepresentable {
    let resourceName: String
    let resourceExtension: String

    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        view.backgroundColor = .white

        guard let url = Bundle.main.url(forResource: resourceName,
                                        withExtension: resourceExtension) else {
            return view
        }

        let item = AVPlayerItem(url: url)
        let player = AVQueuePlayer()
        player.isMuted = true
        player.actionAtItemEnd = .advance

        let looper = AVPlayerLooper(player: player, templateItem: item)
        context.coordinator.looper = looper
        context.coordinator.player = player

        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect
        view.playerLayer.backgroundColor = UIColor.white.cgColor

        player.play()
        return view
    }

    func updateUIView(_ uiView: PlayerView, context: Context) {
        // 返到前景嗰陣確保繼續播
        if context.coordinator.player?.timeControlStatus != .playing {
            context.coordinator.player?.play()
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        var player: AVQueuePlayer?
        var looper: AVPlayerLooper?
    }

    final class PlayerView: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
    }
}
