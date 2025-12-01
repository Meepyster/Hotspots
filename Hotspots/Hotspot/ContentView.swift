//
//  ContentView.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/10/25.
//

import SwiftUI
import MapKit
import CoreLocation
import Observation
import AVFoundation

struct ContentView: View {
  @State private var locationManager = LocationManager()
  @State private var isAppReady = false
  @State private var userPhotos: [Photo] = []
  
  @State private var cameraPosition = MapCameraPosition.region(
    MKCoordinateRegion(
      center: CLLocationCoordinate2D(latitude: 35.9125, longitude: -79.0510),
      span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
    )
  )

  var body: some View {
      if isAppReady {
        MainTabView(
          locationManager: locationManager,
          userPhotos: userPhotos,
          cameraPosition: $cameraPosition,
          onRefreshHome: loadUserPhotos
        )
        .onAppear {
          locationManager.requestPermission()
          if UserDefaults.standard.string(forKey: HotspotsService.userIdKey) == nil {
            print("DEBUG: New userid made: \(HotspotsService.userIdKey)")
            UserDefaults.standard.set(UUID().uuidString, forKey: HotspotsService.userIdKey)
          }
        }
      }
      else {
        SplashScreenView()
          .task {
            do {
              print("DEBUG: Waking up server...")
              var photos = try await HotspotsService.fetchUserPhotos()
              photos.sort { ($0.upvotes - $0.downvotes) > ($1.upvotes - $1.downvotes) }
              self.userPhotos = photos
              print("DEBUG: Loaded \(photos.count) user photos on launch")
              
              try await Task.sleep(nanoseconds: 2_000_000_000)
              withAnimation {
                self.isAppReady = true
              }
            }
            catch {
              print("DEBUG: Error connecting on launch: \(error.localizedDescription)")
              withAnimation {
                self.isAppReady = true
            }
          }
        }
      }
  }
  
  func loadUserPhotos() async {
    do {
      var photos = try await HotspotsService.fetchUserPhotos()
      photos.sort { ($0.upvotes - $0.downvotes) > ($1.upvotes - $1.downvotes) }
      self.userPhotos = photos
    } catch {
      print("DEBUG: Error loading user photos: \(error.localizedDescription)")
    }
  }
}

#Preview {
  ContentView()
}
