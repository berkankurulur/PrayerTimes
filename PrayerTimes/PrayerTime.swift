//
//  PrayerTime.swift
//  PrayerTimes
//
//  Created by Berkan Kurulur on 24.02.2026.
//

import Foundation

struct PrayerTime: Identifiable, Equatable {
    let id: UUID
    let name: String
    let time: Date
    
    init(name: String, time: Date) {
        self.id = UUID()
        self.name = name
        self.time = time
    }
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: time)
    }
    
    static func == (lhs: PrayerTime, rhs: PrayerTime) -> Bool {
        return lhs.id == rhs.id
    }
}

enum Prayer: String, CaseIterable {
    case fajr = "İmsak"
    case sunrise = "Güneş"
    case dhuhr = "Öğle"
    case asr = "İkindi"
    case maghrib = "Akşam"
    case isha = "Yatsı"
}
