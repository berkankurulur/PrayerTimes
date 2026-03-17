//
//  qiblaView.swift
//  PrayerTimes
//
//  Created by Berkan Kurulur on 27.02.2026.
//

import SwiftUI
import CoreLocation
import CoreMotion

class QiblaManager : NSObject,ObservableObject,CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private let motionManager = CMMotionManager()
    
    
    @Published var qiblaAngle : Double = 0
    @Published var deviceHeading : Double = 0
    @Published var arrowAngle : Double = 0
    
    let kaabaLatitude = 21.4225
    let kaabaLongitude = 39.8262
    
    override init() {
        super .init()
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingHeading()
    }
    
    func calculateQibla(from location : CLLocation) {
        let lat1 = location.coordinate.latitude * .pi / 180
        let lon1 = location.coordinate.longitude * .pi / 180
        let lat2 = kaabaLatitude * .pi / 180
        let lon2 = kaabaLongitude * .pi / 180
        
        
        let dLon = lon2 - lon1
        let y = sin(dLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon)
        let bearing = atan2(y, x) * 180 / .pi
        qiblaAngle = (bearing + 360).truncatingRemainder(dividingBy: 360)
    }
    
    func locationManager(_ manager : CLLocationManager, didUpdateHeading newHeading : CLHeading){
        deviceHeading = newHeading.magneticHeading
        arrowAngle = qiblaAngle - deviceHeading
    }
    func locationManager(_ manager : CLLocationManager, didUpdateLocations locations : [CLLocation]) {
        if let location = locations.first {
            calculateQibla(from: location)
        }
    }
    
}

struct QiblaView: View {
    @StateObject private var qiblaManager = QiblaManager()
    
    var body : some View {
        ZStack{
            LinearGradient(colors: [Color(hex: "1a1a2e"), Color(hex: "16213e"), Color(hex: "0f3460")], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            
            VStack(spacing : 40){
                Text("🧭 Kıble Yönü")
                    .font(.system(size: 28,weight : .bold))
                    .foregroundColor(.white)
                    .padding(.top, 40)
                
                ZStack{
                    Circle()
                        .stroke(Color.white.opacity(0.1),lineWidth: 2)
                        .frame(width: 280,height: 280)
                    
                    ForEach(["K", "D", "G", "B"], id: \.self) { direction in
                                            let angle: Double = ["K": 0, "D": 90, "G": 180, "B": 270][direction] ?? 0
                                            Text(direction)
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(.white.opacity(0.5))
                                                .offset(y: -120)
                                                .rotationEffect(.degrees(angle))
                                        }
                    VStack(spacing: 0) {
                                          Image(systemName: "arrowtriangle.up.fill")
                                              .font(.system(size: 50))
                                              .foregroundColor(.green)
                                          Image(systemName: "arrowtriangle.down.fill")
                                              .font(.system(size: 50))
                                              .foregroundColor(.red.opacity(0.5))
                                      }
                                      .rotationEffect(.degrees(qiblaManager.arrowAngle))
                                      .animation(.easeInOut(duration: 0.3), value: qiblaManager.arrowAngle)
                    
                    Text("🕋")
                                            .font(.system(size: 30))
                                            .offset(y: -60)
                                            .rotationEffect(.degrees(qiblaManager.arrowAngle))
                                            .animation(.easeInOut(duration: 0.3), value: qiblaManager.arrowAngle)
                    
                }
                
                VStack(spacing: 8) {
                                    Text("Kıble Açısı")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.6))
                                        .textCase(.uppercase)
                                        .kerning(2)
                                    Text("\(Int(qiblaManager.qiblaAngle))°")
                                        .font(.system(size: 48, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .padding(20)
                                .background(.white.opacity(0.1))
                                .cornerRadius(16)
                                
                                Text("Yeşil ok Kıble yönünü gösteriyor")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.5))
                                
                                Spacer()
            }
            .padding(.horizontal,20)
        }
    }
}
