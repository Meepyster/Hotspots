//
//  MainTabView.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/11/25.
//

import SwiftUI
import MapKit

struct MainTabView: View {
  var locationManager: LocationManager
  var userPhotos: [Photo]
  @Binding var cameraPosition: MapCameraPosition
  var onRefreshHome: () async -> Void
  
  @State private var selectedLocation: CampusLocation?
  
  var body: some View {
    TabView {
      NavigationStack {
        HomeView(photos: userPhotos, onRefresh: onRefreshHome)
      }
      .tabItem {
        Image(systemName: "house.fill");
        Text("Home")
      }
  
      MapView(
        locationManager: locationManager,
        cameraPosition: $cameraPosition,
        selectedLocation: $selectedLocation
      )
      .tabItem {
        Image(systemName: "map.fill");
        Text("Map") }
      
      ProfileView(locationManager: locationManager)
        .tabItem {
          Image(systemName: "person.fill");
          Text("Profile")
        }
    }
    .sheet(item: $selectedLocation) { location in
      LocationDetailView(
        location: location,
        locationManager: locationManager,
        onRefreshHome: onRefreshHome
      )
    }
  }
}
