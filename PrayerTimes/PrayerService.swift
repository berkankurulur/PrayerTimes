//
//  PrayerService.swift
//  PrayerTimes
//
//  Created by Berkan Kurulur on 25.02.2026.
//

import Foundation
import CoreLocation

class PrayerService : ObservableObject {
    @Published var prayers : [PrayerTime] = []
    @Published var isLoading = false
    @Published var errorMessage : String?
    
    func fetchPrayerTimes(location:CLLocation) {
        let lat = location.coordinate.latitude
        let lon = location.coordinate.longitude
        
        let today = Date()
        let calendar = Calendar.current
        let day = calendar.component(.day, from: today)
        let month = calendar.component(.month, from: today)
        let year = calendar.component(.year, from: today)
        
        
        let urlString = "https://api.aladhan.com/v1/timings/\(day)-\(month)-\(year)?latitude=\(lat)&longitude=\(lon)&method=13"
        
        guard let url = URL(string: urlString) else {
            return
        }
        isLoading = true
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
                    DispatchQueue.main.async {
                        self?.isLoading = false
                        
                        if let error = error {
                            self?.errorMessage = error.localizedDescription
                            return
                        }
                        
                        guard let data = data else { return }
                        
                        do {
                            let response = try JSONDecoder().decode(AladhanResponse.self, from: data)
                            self?.prayers = response.toPrayerTimes()
                        } catch {
                            self?.errorMessage = "Veri çözümlenemedi: \(error.localizedDescription)"
                        }
                    }
                }.resume()
        
            }
        }

struct AladhanResponse: Codable {
    let data: AladhanData
    
    func toPrayerTimes() -> [PrayerTime] {
        let timings = data.timings
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone.current
        
        let pairs: [(String, String)] = [
            ("İmsak", timings.fajr),
            ("Güneş", timings.sunrise),
            ("Öğle", timings.dhuhr),
            ("İkindi", timings.asr),
            ("Akşam", timings.maghrib),
            ("Yatsı", timings.isha)
        ]
        
        var result: [PrayerTime] = []
        
        for (name, timeStr) in pairs {
            let cleanTime = timeStr.components(separatedBy: " ").first ?? timeStr
            if let date = formatter.date(from: cleanTime) {
                result.append(PrayerTime(name: name, time: date))
            }
        }
        
        return result
    }
    
}

struct AladhanData: Codable {
    let timings: AladhanTimings
}

struct AladhanTimings: Codable {
    let fajr: String
    let sunrise: String
    let dhuhr: String
    let asr: String
    let maghrib: String
    let isha: String
    
    enum CodingKeys: String, CodingKey {
        case fajr = "Fajr"
        case sunrise = "Sunrise"
        case dhuhr = "Dhuhr"
        case asr = "Asr"
        case maghrib = "Maghrib"
        case isha = "Isha"
    }
}

