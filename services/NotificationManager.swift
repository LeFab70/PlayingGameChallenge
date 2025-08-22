//
//  NotificationManager.swift
//  PlayingGameSwiftDataAPI
//
//  Created by Fabrice Kouonang on 2025-08-11.
//

import Foundation
import UserNotifications
@Observable
class NotificationManager{
    static let shared = NotificationManager() // permet d'avoir un element goblal qui sera accessible partout
    func requestPermission() async{
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            print("Permission notification \(granted) \(granted ? "granted" : "denied")")
        } catch {
            print("Erreur de notification \(error)")
        }
    }
    //func sheduledNotification(title: String, body: String, date: Date)
    func sheduledNotification(){
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification_title") //title
        content.body = String(localized: "notification_body") //body
        content.sound = UNNotificationSound.default
        let trigger=UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)
        let request=UNNotificationRequest(identifier: "localNotification", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error adding notification: \(error)")
            }
        }
    }
    func cancelAllNotification(){
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    func removeNotification(identifier: String){
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["localNotification"])
    }
}
