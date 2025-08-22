//
//  PlayingGameSwiftDataAPIApp.swift
//  PlayingGameSwiftDataAPI
//
//  Created by Fabrice Kouonang on 2025-08-05.
//

import SwiftUI
import SwiftData
import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    return true
  }
}



@main
struct PlayingGameSwiftDataAPIApp: App {
@UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
  var notificationManager:NotificationManager=NotificationManager.shared
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for:Score.self)
                .environment(notificationManager)
                .task {
                    await notificationManager.requestPermission()
                }
        }
        
    }
}
