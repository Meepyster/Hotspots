//
//  MapView.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/11/25.
//

import SwiftUI
import MapKit

struct MapView: View {
  var locationManager: LocationManager
  @Binding var cameraPosition: MapCameraPosition
  @Binding var selectedLocation: CampusLocation?

  let turquoise = Color(red: 0/255, green: 206/255, blue: 209/255)
  let limeGreen = Color(red: 50/255, green: 205/255, blue: 50/255)
  let userDarkGreen = Color(red: 0/255, green: 100/255, blue: 0/255)
  let userLightGreen = Color(red: 144/255, green: 238/255, blue: 144/255)
  
  var pinGradient: LinearGradient {
    LinearGradient(
      colors: [turquoise, limeGreen],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }
  
  var mapOverlayGradient: LinearGradient {
    LinearGradient(colors: [turquoise.opacity(0.15), limeGreen.opacity(0.15)], startPoint: .topLeading, endPoint: .bottomTrailing)
  }
  
  var body: some View {
    Map(position: $cameraPosition) {
      if let userLocation = locationManager.location {
        Annotation("", coordinate: userLocation.coordinate) {
          ZStack {
            Circle().fill(userDarkGreen).frame(width: 20, height: 20)
              .shadow(color: userLightGreen, radius: 8)
            Circle().stroke(Color.white, lineWidth: 2).frame(width: 20, height: 20)
          }
        }
        .annotationTitles(.hidden)
      }
      
      ForEach(CampusData.locations) { location in
        Annotation(location.name, coordinate: location.coordinate) {
          ZStack {
            Circle().fill(pinGradient).stroke(Color.black, lineWidth: 1)
              .frame(width: 44, height: 44).shadow(radius: 4)
            Image(systemName: "antenna.radiowaves.left.and.right")
              .resizable().foregroundStyle(.white).frame(width: 24, height: 24)
          }
          .onTapGesture {
            print("Tapped \(location.name)")
            selectedLocation = location
          }
        }
      }
    }
    .mapStyle(.standard)
    .overlay(mapOverlayGradient.allowsHitTesting(false))
    .ignoresSafeArea()
  }
}
