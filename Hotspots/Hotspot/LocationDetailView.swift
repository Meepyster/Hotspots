//
//  LocationDetailView.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/15/25.
//

import SwiftUI
import CoreLocation

struct LocationDetailView: View {
  let location: CampusLocation
  var locationManager: LocationManager
  var onRefreshHome: () async -> Void
  
  @Environment(\.dismiss) var dismiss
  
  @State private var photos: [Photo] = []
  @State private var isLoading = true
  @State private var showCameraFlow = false
  @State private var showOutOfRangeAlert = false
  
  @State private var capturedImage: UIImage?
  
  let lightTurquoise = Color(red: 235/255, green: 255/255, blue: 255/255)
  let lightGreen = Color(red: 240/255, green: 255/255, blue: 240/255)
  
  var body: some View {
    NavigationStack {
      ZStack(alignment: .bottomTrailing) {
        VStack(spacing: 0) {
          Group {
            if isLoading {
              ProgressView().frame(maxHeight: .infinity)
            } else if photos.isEmpty {
              VStack(spacing: 12) {
                Spacer()
                Image(systemName: "personalhotspot.slash")
                  .font(.system(size: 50))
                  .foregroundStyle(.gray)
                Text("No posts")
                  .font(.title3)
                  .fontWeight(.semibold)
                Text("Be the first to post!")
                  .foregroundStyle(.secondary)
                Spacer()
              }
              .frame(maxWidth: .infinity)
            } else {
              ScrollView {
                LazyVStack(spacing: 16) {
                  ForEach(photos) { photo in
                    PhotoCard(photo: photo, textColor: Color(red: 0/255, green: 80/255, blue: 0/255), isVotingEnabled: true)
                  }
                  Color.clear.frame(height: 80)
                }
                .padding()
              }
            }
          }
        }
        
        Button {
          checkDistanceAndLaunchCamera()
        } label: {
          Image(systemName: "camera.fill")
            .font(.title)
            .foregroundStyle(.white)
            .frame(width: 60, height: 60)
            .background(Color.green)
            .clipShape(Circle())
            .shadow(radius: 4)
        }
        .padding()
      }
      .background(LinearGradient(colors: [lightTurquoise, lightGreen], startPoint: .top, endPoint: .bottom))
      .navigationTitle(location.name)
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Close") {
            dismiss()
          }
        }
      }
    }
    .task {
      await loadPhotos()
    }
    .alert("Out of Range", isPresented: $showOutOfRangeAlert) {
      Button("Ok :<", role: .cancel) { }
    } message: {
      Text("You must be within 50 meters of \(location.name) to post a photo.")
    }
    .fullScreenCover(isPresented: $showCameraFlow) {
      ZStack {
        if let img = capturedImage {
          PostSubmissionView(
            image: img,
            location: location,
            onPostSuccess: handlePostSuccess,
            onCancel: handleCancel
          )
          .transition(.move(edge: .trailing))
        }
        else {
          CameraView(image: $capturedImage, onCancel: { showCameraFlow = false })
        }
      }
      .animation(.default, value: capturedImage)
    }
  }
  
  func handlePostSuccess() {
    showCameraFlow = false
    capturedImage = nil
    Task {
      await loadPhotos()
      await onRefreshHome()
    }
  }
  
  func handleCancel() {
    capturedImage = nil
    showCameraFlow = false
  }
  
  func checkDistanceAndLaunchCamera() {
    guard let userLoc = locationManager.location else {
      print("User location unknown")
      return
    }
    
    let targetLoc = CLLocation(latitude: location.latitude, longitude: location.longitude)
    let distance = userLoc.distance(from: targetLoc)
    
    if distance <= 50 {
      withAnimation {
        capturedImage = nil
        showCameraFlow = true
      }
    } else {
      showOutOfRangeAlert = true
    }
  }
  
  func loadPhotos() async {
    print("DEBUG: Empting to loadPhotos for location: '\(location.name)'")
    isLoading = true
    do {
      var fetched = try await HotspotsService.fetchLocationPhotos(locationName: location.name)
      print("DEBUG: Fetched \(fetched.count) photos for \(location.name)")
      if fetched.isEmpty {
        print("DEBUG: Fetch is empty")
      }
      fetched.sort { ($0.upvotes - $0.downvotes) > ($1.upvotes - $1.downvotes) }
      photos = fetched
    } catch {
      print("DEBUG: Failed to load location photos: \(error)")
    }
    isLoading = false
  }
}
