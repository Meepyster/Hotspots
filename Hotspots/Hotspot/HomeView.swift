//
//  HomeView.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/30/25.
//

import SwiftUI

struct HomeView: View {
  let photos: [Photo]
  var onRefresh: () async -> Void
  
  let darkGreenText = Color(red: 0/255, green: 80/255, blue: 0/255)
  let lightTurquoise = Color(red: 235/255, green: 255/255, blue: 255/255)
  let lightGreen = Color(red: 240/255, green: 255/255, blue: 240/255)

  var backgroundGradient: LinearGradient {
    LinearGradient(colors: [lightTurquoise, lightGreen], startPoint: .topLeading, endPoint: .bottomTrailing)
  }

  var body: some View {
    VStack {
      HStack {
        Text("Your Posts")
          .font(.largeTitle)
          .fontWeight(.bold)
          .foregroundStyle(darkGreenText)
        Spacer()
        
        Button {
          Task {
            await onRefresh()
          }
        } label: {
          Image(systemName: "arrow.clockwise")
            .font(.title2)
            .foregroundStyle(darkGreenText)
        }
      }
      .padding()
      
      if photos.isEmpty {
        ContentUnavailableView(
          "No Posts Yet",
          systemImage: "personalhotspot.slash",
          description: Text("Take photos at hotspots to see them here.")
        )
        .foregroundStyle(darkGreenText)
        Spacer()
      }
      else {
        ScrollView {
          LazyVStack(spacing: 16) {
            ForEach(photos) { photo in
              PhotoCard(photo: photo, textColor: darkGreenText, isVotingEnabled: false)
            }
          }
          .padding()
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(backgroundGradient)
  }
}
