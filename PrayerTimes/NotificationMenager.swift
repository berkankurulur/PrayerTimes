//
//  NotificationMenager.swift
//  PrayerTimes
//
//  Created by Berkan Kurulur on 26.02.2026.
//

import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert,.sound,.badge])  {
            granted , error in print(granted ?  "Bildirim izn verildi" : "Bildirim izin reddedildi")
        }
    }
    
    func schedulePrayerNotifications(prayers : [PrayerTime], minutesBefore : Int = 10) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        for prayer in prayers {
            let content = UNMutableNotificationContent()
            content.title = "🕌 \(prayer.name) Vakti Yaklaşıyor"
            content.body = "\(prayer.name) namazına \(minutesBefore) dakika kaldı. (\(prayer.timeString))"
            content.sound = .default
            
            
            var triggerDate = Calendar.current.dateComponents([.hour,.minute], from: prayer.time)
            let originalMinute = triggerDate.minute ?? 0
            let originalHour = triggerDate.hour ?? 0
            let totalMinutes = originalHour * 60 + originalMinute - minutesBefore
            triggerDate.hour = totalMinutes / 60
            triggerDate.minute = totalMinutes % 60
            
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: true)
            let request = UNNotificationRequest(identifier: prayer.name, content: content, trigger: trigger)
            
            
            UNUserNotificationCenter.current().add(request)
            
                
        }
        
        
    }
    
}
