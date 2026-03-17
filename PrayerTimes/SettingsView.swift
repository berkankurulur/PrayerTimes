//
//  SettingsView.swift
//  PrayerTimes
//
//  Created by Berkan Kurulur on 27.02.2026.
//

import SwiftUI

struct SettingsView: View {
    @Binding var minutesBefore: Int
    @Binding var isDarkMode: Bool
    
    var bgColors: [Color] {
        isDarkMode
            ? [Color(hex: "0d1b2a"), Color(hex: "1b263b"), Color(hex: "415a77")]
            : [Color(hex: "e8f4f8"), Color(hex: "c9e4f0"), Color(hex: "a8d5e8")]
    }
    
    var textColor: Color { isDarkMode ? .white : Color(hex: "1a1a2e") }
    var subColor: Color { isDarkMode ? .white.opacity(0.6) : Color(hex: "1a1a2e").opacity(0.5) }
    
    var body: some View {
        ZStack {
            LinearGradient(colors: bgColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("⚙️ Ayarlar")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(textColor)
                    .padding(.top, 20)
                
                VStack(spacing: 0) {
                    // Tema
                    HStack {
                        Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")
                            .foregroundColor(.yellow)
                            .frame(width: 30)
                        Text("Karanlık Tema")
                            .foregroundColor(textColor)
                        Spacer()
                        Toggle("", isOn: $isDarkMode)
                            .tint(.yellow)
                    }
                    .padding(16)
                    
                    Divider()
                        .background(isDarkMode ? Color.white.opacity(0.08) : Color.black.opacity(0.08))
                    
                    // Bildirim süresi
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "bell.fill")
                                .foregroundColor(.yellow)
                                .frame(width: 30)
                            Text("Bildirim Zamanı")
                                .foregroundColor(textColor)
                            Spacer()
                            Text("\(minutesBefore) dk önce")
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundColor(.yellow)
                        }
                        
                        Slider(value: Binding(
                            get: { Double(minutesBefore) },
                            set: { minutesBefore = Int($0) }
                        ), in: 1...30, step: 1)
                        .tint(.yellow)
                        
                        HStack {
                            Text("1 dk")
                                .font(.caption)
                                .foregroundColor(subColor)
                            Spacer()
                            Text("30 dk")
                                .font(.caption)
                                .foregroundColor(subColor)
                        }
                    }
                    .padding(16)
                }
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isDarkMode ? Color.white.opacity(0.06) : Color.white.opacity(0.7))
                )
                
                // Uygulama hakkında
                VStack(spacing: 0) {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.yellow)
                            .frame(width: 30)
                        Text("Versiyon")
                            .foregroundColor(textColor)
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(subColor)
                    }
                    .padding(16)
                    
                    Divider()
                        .background(isDarkMode ? Color.white.opacity(0.08) : Color.black.opacity(0.08))
                    
                    HStack {
                        Image(systemName: "globe")
                            .foregroundColor(.yellow)
                            .frame(width: 30)
                        Text("Vakitler")
                            .foregroundColor(textColor)
                        Spacer()
                        Text("Aladhan API")
                            .foregroundColor(subColor)
                            .font(.caption)
                    }
                    .padding(16)
                    
                    Divider()
                        .background(isDarkMode ? Color.white.opacity(0.08) : Color.black.opacity(0.08))
                    
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.yellow)
                            .frame(width: 30)
                        Text("Konum")
                            .foregroundColor(textColor)
                        Spacer()
                        Text("GPS tabanlı")
                            .foregroundColor(subColor)
                            .font(.caption)
                    }
                    .padding(16)
                }
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isDarkMode ? Color.white.opacity(0.06) : Color.white.opacity(0.7))
                )
                
                Text("🕌 Namaz vakitleri konumunuza göre\notomatik hesaplanmaktadır.")
                    .font(.caption)
                    .foregroundColor(subColor)
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .padding(.horizontal, 20)
        }
    }
 }
