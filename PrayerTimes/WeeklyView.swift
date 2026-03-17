//
//  WeeklyView.swift
//  PrayerTimes
//
//  Created by Berkan Kurulur on 27.02.2026.
//

import SwiftUI
import CoreLocation

struct WeeklyView: View {
    let isDarkMode: Bool
    let location: CLLocation?
    
    @State private var weeklyPrayers: [[PrayerTime]] = []
    @State private var isLoading = false
    @State private var selectedDay = 0
    
    var bgColors: [Color] {
        isDarkMode
            ? [Color(hex: "0d1b2a"), Color(hex: "1b263b"), Color(hex: "415a77")]
            : [Color(hex: "e8f4f8"), Color(hex: "c9e4f0"), Color(hex: "a8d5e8")]
    }
    
    var textColor: Color { isDarkMode ? .white : Color(hex: "1a1a2e") }
    var subColor: Color { isDarkMode ? .white.opacity(0.6) : Color(hex: "1a1a2e").opacity(0.5) }
    
    let dayNames = ["Bugün", "Yarın", "2 Gün", "3 Gün", "4 Gün", "5 Gün", "6 Gün"]
    
    var body: some View {
        ZStack {
            LinearGradient(colors: bgColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("📅 Haftalık Vakitler")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(textColor)
                    .padding(.top, 20)
                
                // Gün seçici
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(0..<7, id: \.self) { i in
                            let date = Calendar.current.date(byAdding: .day, value: i, to: Date()) ?? Date()
                            VStack(spacing : 4) {
                                Text(dayNames[i])
                                    .font(.system(size: 11, weight: .medium))
                                Text(date.formatted(.dateTime.day().month()))
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(selectedDay == i ? Color.yellow : Color.yellow.opacity(0.1))
                            )
                            .foregroundColor(selectedDay == i ? Color(hex: "1a1a2e") : textColor)
                            .onTapGesture {
                                withAnimation { selectedDay = i }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                // Seçili günün vakitleri
                if isLoading {
                    Spacer()
                    ProgressView().tint(textColor).scaleEffect(1.5)
                    Spacer()
                } else if weeklyPrayers.indices.contains(selectedDay) {
                    VStack(spacing: 0) {
                        ForEach(weeklyPrayers[selectedDay]) { prayer in
                            HStack {
                                Circle()
                                    .fill(Color.yellow.opacity(0.3))
                                    .frame(width: 8, height: 8)
                                Text(prayer.name)
                                    .font(.system(size: 16))
                                    .foregroundColor(textColor)
                                Spacer()
                                Text(prayer.timeString)
                                    .font(.system(size: 16, design: .monospaced))
                                    .foregroundColor(textColor.opacity(0.8))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                            
                            if prayer.id != weeklyPrayers[selectedDay].last?.id {
                                Divider()
                                    .background(isDarkMode ? Color.white.opacity(0.08) : Color.black.opacity(0.08))
                            }
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(isDarkMode ? Color.white.opacity(0.06) : Color.white.opacity(0.7))
                    )
                    .padding(.horizontal, 20)
                }
                
                Spacer()
            }
        }
        .onAppear { fetchWeeklyPrayers() }
    }
    
    func fetchWeeklyPrayers() {
        let loc = location ?? CLLocation(latitude: 41.0082, longitude: 28.9784)
        isLoading = true
        weeklyPrayers = []
        
        let group = DispatchGroup()
        var results: [Int: [PrayerTime]] = [:]
        
        for i in 0..<7 {
            group.enter()
            let date = Calendar.current.date(byAdding: .day, value: i, to: Date()) ?? Date()
            let cal = Calendar.current
            let day = cal.component(.day, from: date)
            let month = cal.component(.month, from: date)
            let year = cal.component(.year, from: date)
            let lat = loc.coordinate.latitude
            let lon = loc.coordinate.longitude
            
            let urlString = "https://api.aladhan.com/v1/timings/\(day)-\(month)-\(year)?latitude=\(lat)&longitude=\(lon)&method=13"
            
            guard let url = URL(string: urlString) else { group.leave(); continue }
            
            URLSession.shared.dataTask(with: url) { data, _, _ in
                defer { group.leave() }
                guard let data = data,
                      let response = try? JSONDecoder().decode(AladhanResponse.self, from: data) else { return }
                results[i] = response.toPrayerTimes()
            }.resume()
        }
        
        group.notify(queue: .main) {
            isLoading = false
            weeklyPrayers = (0..<7).compactMap { results[$0] }
        }
    }
}
