//
//  LocationManager.swift
//  PrayerTimes
//
//  Created by Berkan Kurulur on 24.02.2026.
//

import CoreLocation
import Combine

class LocationManager : NSObject,ObservableObject,CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    
    @Published var location : CLLocation?
    @Published var authorizationStatus : CLAuthorizationStatus = .notDetermined
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }
    
    func requestLocation() {
        manager.requestWhenInUseAuthorization()
        func requestLocation() {
            manager.requestWhenInUseAuthorization()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.manager.startUpdatingLocation()
            }
        }
        manager.startUpdatingLocation()
    }
    
    func locationManager(_ manager:CLLocationManager,didUpdateLocations locations:[CLLocation]) {
        location = locations.first
    }
    
    func locationManager(_ manager:CLLocationManager,didFailWithError error : Error) {
        print("Konum hatası : \(error.localizedDescription)")
    }
    
    func locationManagerDidChangeAuthorization(_ manager:CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        if manager.authorizationStatus == .authorizedWhenInUse {
            manager.requestLocation()
        }
    }
}
