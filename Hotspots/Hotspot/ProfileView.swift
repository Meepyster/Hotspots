//
//  ProfileView.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/10/25.
//

import SwiftUI

struct ProfileView: View {
  @Bindable var locationManager: LocationManager
  @AppStorage("username") private var username: String = ""
  
  let lightTurquoise = Color(red: 200/255, green: 245/255, blue: 245/255)
  let lightGreen = Color(red: 210/255, green: 255/255, blue: 210/255)

  var backgroundGradient: LinearGradient {
    LinearGradient(colors: [lightTurquoise, lightGreen], startPoint: .topLeading, endPoint: .bottomTrailing)
  }
  
  var body: some View {
    NavigationStack {
      Form {
        Section("User") {
          TextField("Username", text: $username)
          VStack(alignment: .leading, spacing: 4) {
            Text("Your UUID").font(.caption)
            Text(HotspotsService.currentUserId)
              .font(.system(.caption, design: .monospaced))
              .textSelection(.enabled)
              .foregroundStyle(.gray)
          }
          .padding(.vertical, 4)
        }
        
        Section("Developer Settings") {
          Toggle(isOn: $locationManager.isSpoofing) {
            VStack(alignment: .leading) {
              Text("Spoof Location")
              Text(locationManager.isSpoofing ? "Location locked to The Pit" : "Using Real GPS")
                .font(.caption).foregroundStyle(.secondary)
            }
          }
          .tint(.green)
          
          Button {
            locationManager.reloadLocation()
          } label: {
            Label("Reload GPS", systemImage: "arrow.clockwise")
          }
          .disabled(locationManager.isSpoofing)
        }
        
        Section {
          Text("Hello Hello, Hotspots!")
            .font(.caption)
            .frame(maxWidth: .infinity, alignment: .center)
            .listRowBackground(Color.clear)

        }
      }
      .navigationTitle("Profile")
      .background(backgroundGradient)
    }
  }
}
