//
//  PostSubmissionView.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/16/25.
//

import SwiftUI

struct PostSubmissionView: View {
  let image: UIImage
  let location: CampusLocation
  var onPostSuccess: () -> Void
  var onCancel: () -> Void
  
  @State private var name: String = ""
  @State private var description: String = ""
  @State private var isUploading = false
  
  var body: some View {
    NavigationStack {
      Form {
        Section {
          HStack {
            Spacer()
            Image(uiImage: image)
              .resizable()
              .scaledToFit()
              .frame(height: 200)
              .cornerRadius(12)
            Spacer()
          }
          .listRowBackground(Color.clear)
        }
        
        Section("Details") {
          TextField("Name", text: $name)
          TextField("Description", text: $description)
        }
        
        Section {
          Button(action: uploadPost) {
            if isUploading {
              ProgressView()
                .frame(maxWidth: .infinity)
            } else {
              Text("Post to \(location.name)")
                .fontWeight(.bold)
                .frame(maxWidth: .infinity)
            }
          }
          .tint(.green)
          .disabled(isUploading)
        }
      }
      .navigationTitle("New Post")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") { onCancel() }
        }
      }
    }
  }
  
  func uploadPost() {
    print("DEBUG: Starting upload to \(location.name)")
    isUploading = true
    let finalName = name.isEmpty ? "nameless..." : name
    let finalDesc = description.isEmpty ? "speaks for itself" : description
    let imageData = image.jpegData(compressionQuality: 0.6)
    Task {
      do {
        let photo = try await HotspotsService.uploadPhoto(
          image: imageData!,
          locationName: location.name,
          title: finalName,
          description: finalDesc,
          latitude: location.latitude,
          longitude: location.longitude
        )
        print("DEBUG: uploaded Photo ID: \(photo.id)")
        isUploading = false
        onPostSuccess()
      }
      catch {
        print("DEBUG: failed: \(error)")
        isUploading = false
      }
    }
  }
}
