//
//  PhotoDetailView.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/29/25.
//

import SwiftUI

struct PhotoDetailView: View {
  let photo: Photo
  @Environment(\.dismiss) var dismiss
  
  var body: some View {
    NavigationStack {
      ScrollView(showsIndicators: false) {
        VStack(alignment: .leading, spacing: 16) {
          AsyncImage(url: URL(string: photo.imageUrl)) { img in
            if let image = img.image {
              image
                .resizable()
                .scaledToFit()
                .cornerRadius(12)
                .shadow(radius: 5)
            }
            else {
              Rectangle()
                .fill(Color.gray.opacity(0.1))
                .frame(height: 300)
                .overlay(ProgressView())
            }
          }
          
          VStack(alignment: .leading, spacing: 8) {
            Text(photo.title ?? "Nameless...")
              .font(.largeTitle)
              .fontWeight(.bold)
            
            HStack {
              Image(systemName: "mappin.and.ellipse")
                .foregroundStyle(.green)
              Text(photo.locationName)
                .font(.headline)
                .foregroundStyle(.secondary)
            }
            Divider()
            Text("Description")
              .font(.headline)
              .padding(.top, 4)
            Text(photo.description ?? "Speaks for itself")
              .font(.body)
              .foregroundStyle(.primary)
              .padding(.top, 2)
            
            Spacer()
          }
          .padding(.horizontal)
        }
        .padding()
      }
      .navigationTitle("Photo Details")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Close") {
            dismiss()
          }
        }
      }
    }
  }
}
