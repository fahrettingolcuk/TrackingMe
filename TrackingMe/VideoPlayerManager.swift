//
//  VideoPlayerManager.swift
//  TrackingMe
//
//  Created by Fahrettin Gölcük on 27.03.2026.
//

import AVFoundation
import AVKit
import AppKit

class VideoPlayerManager {
  private var player: AVPlayer?
  private var playerWindow: NSWindow?
  private var videoURL: URL?
  
  func setVideo(url: URL) {
    videoURL = url
    setupPlayer(url: url)
  }
  
  private func setupPlayer(url: URL) {
    let playerItem = AVPlayerItem(url: url)
    player = AVPlayer(playerItem: playerItem)
    
    // Loop
    NotificationCenter.default.addObserver(
      forName: .AVPlayerItemDidPlayToEndTime,
      object: playerItem,
      queue: .main
    ) { [weak self] _ in
      self?.player?.seek(to: .zero)
      self?.player?.play()
    }
    
    let playerView = AVPlayerView()
    playerView.player = player
    playerView.controlsStyle = .none
    
    if playerWindow == nil {
      let screen = NSScreen.main ?? NSScreen.screens[0]
      let window = NSWindow(
        contentRect: screen.frame,
        styleMask: [.borderless],
        backing: .buffered,
        defer: false
      )
      window.level = .floating
      window.backgroundColor = .black
      window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
      window.contentView = playerView
      playerWindow = window
    } else {
      playerWindow?.contentView = playerView
    }
  }
  
  func play() {
    guard videoURL != nil else { return }
    playerWindow?.makeKeyAndOrderFront(nil)
    playerWindow?.setFrame(NSScreen.main?.frame ?? .zero, display: true)
    player?.play()
  }
  
  func pause() {
    player?.pause()
    playerWindow?.orderOut(nil)
  }
}
