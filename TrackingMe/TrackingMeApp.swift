//
//  TrackingMeApp.swift
//  TrackingMe
//
//  Created by Fahrettin Gölcük on 27.03.2026.
//

import SwiftUI

@main
struct TrackingMeApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
      Settings { EmptyView() }
    }
}
