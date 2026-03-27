//
//  AppDelegate.swift
//  TrackingMe
//
//  Created by Fahrettin Gölcük on 27.03.2026.
//

import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
  var statusBarController: StatusBarController?
  
  func applicationDidFinishLaunching(_ notification: Notification) {
    // Hide dock icon
    NSApp.setActivationPolicy(.accessory)
    statusBarController = StatusBarController()
  }
}
