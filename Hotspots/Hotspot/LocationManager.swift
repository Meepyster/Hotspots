//
//  LocationManager.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/10/25.
//

import Foundation
import CoreLocation
import Observation

@Observable
class LocationManager: NSObject, CLLocationManagerDelegate {
  private let locationManager = CLLocationManager()
  
  var authorizationStatus: CLAuthorizationStatus?
  var location: CLLocation?
  
  var isSpoofing = true {
    didSet {
      if isSpoofing {
        self.location = spoofedLocation
      } else {
        locationManager.startUpdatingLocation()
      }
    }
  }
  
  private let spoofedLocation = CLLocation(latitude: 35.9103, longitude: -79.0485)
  
  override init() {
    super.init()
    locationManager.delegate = self
    
    if isSpoofing {
      self.location = spoofedLocation
    }
  }
  
  func requestPermission() {
    let currentStatus = locationManager.authorizationStatus
    
    switch currentStatus {
    case .notDetermined:
      locationManager.requestWhenInUseAuthorization()
    case .authorizedAlways, .authorizedWhenInUse:
      locationManager.startUpdatingLocation()
    default:
      break
    }
  }
  
  func reloadLocation() {
    guard !isSpoofing else { return }
    locationManager.stopUpdatingLocation()
    locationManager.startUpdatingLocation()
  }
  
  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    self.authorizationStatus = manager.authorizationStatus
    if manager.authorizationStatus == .authorizedWhenInUse ||
        manager.authorizationStatus == .authorizedAlways {
      manager.startUpdatingLocation()
    }
  }
  
  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    if isSpoofing { return }
    guard let latestLocation = locations.last else { return }
    self.location = latestLocation
  }
  
  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    print("Location manager failed: \(error.localizedDescription)")
  }
}
