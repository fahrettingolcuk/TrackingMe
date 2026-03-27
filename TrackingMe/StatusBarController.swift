//
//  StatusBarController.swift
//  TrackingMe
//
//  Created by Fahrettin Gölcük on 27.03.2026.
//

import AppKit
import UniformTypeIdentifiers
import SwiftUI

class StatusBarController {
  
  private var currentMode: AppMode = .videoPlayer
  private var modeMenuItem: NSMenuItem?
  
  enum AppMode {
    case videoPlayer
    case safariController
  }
  
  private var statusItem: NSStatusItem
  private var faceDetectionManager = FaceDetectionManager()
  private var videoPlayerManager = VideoPlayerManager()
  private var previewWindow: NSWindow?
  init() {
    statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    
    if let button = statusItem.button {
      button.image = NSImage(systemSymbolName: "eye.slash", accessibilityDescription: "FaceAwayPlayer")
    }
    
    setupMenu()
    
    faceDetectionManager.onFaceDisappeared = { [weak self] in
      DispatchQueue.main.async {
        self?.videoPlayerManager.play()
        self?.updateIcon(faceVisible: false)
      }
    }
    
    faceDetectionManager.onFaceAppeared = { [weak self] in
      DispatchQueue.main.async {
        self?.videoPlayerManager.pause()
        self?.updateIcon(faceVisible: true)
      }
    }
    
    faceDetectionManager.start()
    
    switchToSafari()
  }
  
  private func setupMenu() {
    let menu = NSMenu()
    
    let selectVideo = NSMenuItem(title: "Select Video", action: #selector(selectVideo), keyEquivalent: "")
    selectVideo.target = self
    menu.addItem(selectVideo)
    
    menu.addItem(NSMenuItem.separator())
    
    let quit = NSMenuItem(title: "Exit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    menu.addItem(quit)
    
    statusItem.menu = menu
    let showPreview = NSMenuItem(title: "Camera Preview", action: #selector(togglePreview), keyEquivalent: "p")
    showPreview.target = self
    menu.insertItem(showPreview, at: 0)
    
    let videoMode = NSMenuItem(title: "🎬 Video Player", action: #selector(switchToVideoPlayer), keyEquivalent: "1")
    videoMode.target = self
    menu.addItem(videoMode)
    
    let safariMode = NSMenuItem(title: "🌐 Safari Controller", action: #selector(switchToSafari), keyEquivalent: "2")
    safariMode.target = self
    menu.addItem(safariMode)
    
    menu.addItem(NSMenuItem.separator())

  }
  
  @objc private func selectVideo() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.movie, .mpeg4Movie, .quickTimeMovie]
    panel.canChooseFiles = true
    panel.canChooseDirectories = false
    
    if panel.runModal() == .OK, let url = panel.url {
      videoPlayerManager.setVideo(url: url)
    }
  }
  
  private func updateIcon(faceVisible: Bool) {
    let symbolName = faceVisible ? "eye" : "eye.slash"
    statusItem.button?.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)
  }
  
  @objc private func togglePreview() {
    if let window = previewWindow, window.isVisible {
      window.orderOut(nil)
      return
    }
    
    let view = NSHostingView(rootView: CameraPreviewView(manager: faceDetectionManager))
    
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 280, height: 200),
      styleMask: [.titled, .closable, .resizable],
      backing: .buffered,
      defer: false
    )
    window.title = "Camera"
    window.contentView = view
    window.center()
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    previewWindow = window
  }
  
  @objc private func switchToVideoPlayer() {
    currentMode = .videoPlayer
    print("🎬 Video Player mode active")
    
    faceDetectionManager.onFaceDisappeared = { [weak self] in
      DispatchQueue.main.async {
        self?.videoPlayerManager.play()
        self?.updateIcon(faceVisible: false)
      }
    }
    
    faceDetectionManager.onFaceAppeared = { [weak self] in
      DispatchQueue.main.async {
        self?.videoPlayerManager.pause()
        self?.updateIcon(faceVisible: true)
      }
    }
  }
  
  @objc private func switchToSafari() {
    currentMode = .safariController
    videoPlayerManager.pause()
    print("🌐 Safari Controller moduna geçildi")
    
    faceDetectionManager.onFaceDisappeared = { [weak self] in
      DispatchQueue.main.async {
        self?.pauseSafariVideo()
        self?.updateIcon(faceVisible: false)
      }
    }
    
    faceDetectionManager.onFaceAppeared = { [weak self] in
      DispatchQueue.main.async {
        self?.playSafariVideo()
        self?.updateIcon(faceVisible: true)
      }
    }
  }
  
  private func pauseSafariVideo() {
    runAppleScript("""
    tell application "Safari"
        do JavaScript "document.querySelector('video')?.pause()" in current tab of front window
    end tell
    """)
    print("⏸️ Safari video paused")
  }
  
  private func playSafariVideo() {
    runAppleScript("""
    tell application "Safari"
        do JavaScript "document.querySelector('video')?.play()" in current tab of front window
    end tell
    """)
    print("▶️ Safari video playing")
  }
  
  private func runAppleScript(_ source: String) {
    var error: NSDictionary?
    NSAppleScript(source: source)?.executeAndReturnError(&error)
    if let error { print("❌ AppleScript error: \(error)") }
  }
}
