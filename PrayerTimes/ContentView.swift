//
//  ContentView.swift
//  PrayerTimes
//
//  Created by Berkan Kurulur on 24.02.2026.
//
import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var prayerService = PrayerService()
    @AppStorage("minutesBefore") private var minutesBefore = 10
    @AppStorage("isDarkMode") private var isDarkMode = true
    @State private var currentTime = Date()
    @State private var cityName = ""
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var nextPrayer: PrayerTime? {
        let calendar = Calendar.current
        let nowComponents = calendar.dateComponents([.hour, .minute], from: currentTime)
        let nowMinutes = (nowComponents.hour ?? 0) * 60 + (nowComponents.minute ?? 0)
        return prayerService.prayers.first { prayer in
            let prayerComponents = calendar.dateComponents([.hour, .minute], from: prayer.time)
            let prayerMinutes = (prayerComponents.hour ?? 0) * 60 + (prayerComponents.minute ?? 0)
            return prayerMinutes > nowMinutes
        }
    }
    
    var countdownText: String {
        guard let next = nextPrayer else { return "" }
        let calendar = Calendar.current
        let nowComponents = calendar.dateComponents([.hour, .minute, .second], from: currentTime)
        let prayerComponents = calendar.dateComponents([.hour, .minute], from: next.time)
        
        let nowSeconds = (nowComponents.hour ?? 0) * 3600 + (nowComponents.minute ?? 0) * 60 + (nowComponents.second ?? 0)
        let prayerSeconds = (prayerComponents.hour ?? 0) * 3600 + (prayerComponents.minute ?? 0) * 60
        
        var diff = prayerSeconds - nowSeconds
        if diff < 0 { diff += 86400 }
        
        let h = diff / 3600
        let m = (diff % 3600) / 60
        let s = diff % 60
        
        if h > 0 {
            return String(format: "%02d:%02d:%02d", h, m, s)
        } else {
            return String(format: "%02d:%02d", m, s)
        }
    }
    
    var bgColors: [Color] {
        isDarkMode
            ? [Color(hex: "0d1b2a"), Color(hex: "1b263b"), Color(hex: "415a77")]
            : [Color(hex: "e8f4f8"), Color(hex: "c9e4f0"), Color(hex: "a8d5e8")]
    }
    
    var textColor: Color { isDarkMode ? .white : Color(hex: "1a1a2e") }
    var subColor: Color { isDarkMode ? .white.opacity(0.6) : Color(hex: "1a1a2e").opacity(0.5) }
    
    var body: some View {
        TabView {
            mainView
                .tabItem { Label("Vakitler", systemImage: "clock") }
            
            WeeklyView(isDarkMode: isDarkMode, location: locationManager.location)
                .tabItem { Label("Haftalık", systemImage: "calendar") }
            
            QiblaView()
                .tabItem { Label("Kıble", systemImage: "location.north") }
            
            SettingsView(minutesBefore: $minutesBefore, isDarkMode: $isDarkMode)
                .tabItem { Label("Ayarlar", systemImage: "gear") }
        }
        .accentColor(.yellow)
        .onAppear {
            locationManager.requestLocation()
            let testLocation = CLLocation(latitude: 41.0082, longitude: 28.9784)
            prayerService.fetchPrayerTimes(location: testLocation)
            NotificationManager.shared.requestPermission()
            getCityName(from: testLocation)
        }
        .onChange(of: locationManager.location) { newLocation in
            if let location = newLocation {
                prayerService.fetchPrayerTimes(location: location)
                getCityName(from: location)
            }
        }
        .onChange(of: prayerService.prayers) { prayers in
            NotificationManager.shared.schedulePrayerNotifications(prayers: prayers, minutesBefore: minutesBefore)
        }
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }
    
    var mainView: some View {
        ZStack {
            LinearGradient(colors: bgColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Image(systemName: "location.fill")
                                .font(.caption)
                                .foregroundColor(.yellow)
                            Text(cityName.isEmpty ? "Konum alınıyor..." : cityName)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(subColor)
                        }
                        Text(Date().formatted(.dateTime.day().month(.wide).year()))
                            .font(.system(size: 13))
                            .foregroundColor(subColor)
                    }
                    Spacer()
                    Button {
                        withAnimation { isDarkMode.toggle() }
                    } label: {
                        Image(systemName: isDarkMode ? "sun.max.fill" : "moon.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.yellow)
                            .padding(10)
                            .background(Color.yellow.opacity(0.15))
                            .clipShape(Circle())
                    }
                }
                .padding(.top, 10)
                
                // Sıradaki namaz kartı
                if let next = nextPrayer {
                    VStack(spacing: 6) {
                        Text("Sıradaki Namaz")
                            .font(.caption)
                            .foregroundColor(subColor)
                            .textCase(.uppercase)
                            .kerning(2)
                        
                        Text(next.name)
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundColor(.yellow)
                        
                        Text(next.timeString)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(textColor)
                        
                        HStack(spacing: 6) {
                            Image(systemName: "timer")
                                .font(.caption)
                            Text(countdownText)
                                .font(.system(size: 22, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(.yellow.opacity(0.9))
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(isDarkMode ? Color.white.opacity(0.08) : Color.white.opacity(0.6))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
                
                // Vakitler listesi
                if prayerService.isLoading {
                    Spacer()
                    ProgressView().tint(textColor).scaleEffect(1.5)
                    Spacer()
                } else {
                    VStack(spacing: 0) {
                        ForEach(prayerService.prayers) { prayer in
                            PrayerRow(prayer: prayer, isNext: prayer.id == nextPrayer?.id, isDarkMode: isDarkMode)
                            if prayer.id != prayerService.prayers.last?.id {
                                Divider()
                                    .background(isDarkMode ? Color.white.opacity(0.08) : Color.black.opacity(0.08))
                            }
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(isDarkMode ? Color.white.opacity(0.06) : Color.white.opacity(0.7))
                    )
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
        }
    }
    
    func getCityName(from location: CLLocation) {
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { placemarks, _ in
            if let city = placemarks?.first?.locality {
                DispatchQueue.main.async {
                    withAnimation { cityName = city }
                }
            }
        }
    }
}

struct PrayerRow: View {
    let prayer: PrayerTime
    let isNext: Bool
    let isDarkMode: Bool
    
    var textColor: Color { isDarkMode ? .white : Color(hex: "1a1a2e") }
    
    var body: some View {
        HStack {
            Circle()
                .fill(isNext ? Color.yellow : Color.yellow.opacity(0.15))
                .frame(width: 8, height: 8)
            
            Text(prayer.name)
                .font(.system(size: 16, weight: isNext ? .bold : .regular))
                .foregroundColor(isNext ? .yellow : textColor)
            
            Spacer()
            
            Text(prayer.timeString)
                .font(.system(size: 16, weight: isNext ? .bold : .regular, design: .monospaced))
                .foregroundColor(isNext ? .yellow : textColor.opacity(0.8))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(isNext ? Color.yellow.opacity(0.08) : Color.clear)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
#Preview {
    ContentView()
}
