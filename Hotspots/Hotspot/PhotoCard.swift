//
//  PhotoCard.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/16/25.
//

import SwiftUI

struct PhotoCard: View {
  let photo: Photo
  let textColor: Color
  let isVotingEnabled: Bool
  
  @State private var localUpvotes: Int = 0
  @State private var localDownvotes: Int = 0
  @State private var voteSelection: VoteType = .none
  @State private var showDetail = false
  
  enum VoteType {
    case none, up, down
  }
  
  var totalScore: Int {
    localUpvotes - localDownvotes
  }
  
  var body: some View {
    VStack(alignment: .leading) {
      HStack {
        Image(systemName: "mappin.and.ellipse")
          .foregroundStyle(.green)
        Text(photo.locationName)
          .font(.headline)
          .foregroundStyle(textColor)
        Spacer()
        Text(photo.createdAt.prefix(10))
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      .padding(.horizontal)
      .padding(.top, 8)
      
      AsyncImage(url: URL(string: photo.imageUrl)) { phase in
        switch phase {
        case .success(let image):
          image.resizable().aspectRatio(contentMode: .fill)
        case .failure:
          Rectangle().fill(Color.gray.opacity(0.3))
            .overlay(Image(systemName: "exclamationmark.triangle"))
        case .empty:
          Rectangle().fill(Color.gray.opacity(0.1)).overlay(ProgressView())
        @unknown default:
          EmptyView()
        }
      }
      .frame(height: 250)
      .frame(maxWidth: .infinity)
      .clipped()
      .contentShape(Rectangle())
      .onTapGesture {
        showDetail = true
      }
      
      HStack(spacing: 8) {
        if let title = photo.title, !title.isEmpty {
          Text(title)
            .fontWeight(.medium)
            .foregroundStyle(textColor)
        }
        
        Spacer()
        
        if isVotingEnabled {
          Button {
            handleVote(type: .up)
          } label: {
            Image(systemName: voteSelection == .up ? "arrow.up.circle.fill" : "arrow.up.circle")
              .font(.largeTitle)
              .frame(width: 44, height: 44)
              .contentShape(Rectangle())
              .foregroundStyle(voteSelection == .up ? .green : .gray)
              .shadow(color: voteSelection == .up ? .green.opacity(0.5) : .clear, radius: 5)
          }
          
          HStack(spacing: 4) {
            if totalScore > 20 {
              Text("🔥")
              Text("\(totalScore)")
                .font(.headline)
                .foregroundStyle(.orange)
                .shadow(color: .orange.opacity(0.6), radius: 4)
            } else if totalScore < 0 {
              Text("\(totalScore)")
                .font(.headline)
                .foregroundStyle(.red)
            } else {
              Text("\(totalScore)")
                .font(.headline)
                .foregroundStyle(textColor)
            }
          }
          .frame(minWidth: 20)
          
          Button {
            handleVote(type: .down)
          } label: {
            Image(systemName: voteSelection == .down ? "arrow.down.circle.fill" : "arrow.down.circle")
              .font(.largeTitle)
              .frame(width: 44, height: 44)
              .contentShape(Rectangle())
              .foregroundStyle(voteSelection == .down ? .red : .gray)
              .shadow(color: voteSelection == .down ? .red.opacity(0.5) : .clear, radius: 5)
          }
        } else {
          HStack(spacing: 4) {
            if totalScore > 20 {
              Text("🔥")
              Text("\(totalScore)")
                .foregroundStyle(.orange)
            } else {
              Image(systemName: "star.fill")
                .foregroundStyle(.green)
              Text("\(totalScore)")
                .foregroundStyle(textColor)
            }
          }
        }
      }
      .padding()
    }
    .background(Color(.systemBackground).opacity(0.7))
    .cornerRadius(12)
    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    .sheet(isPresented: $showDetail) {
      PhotoDetailView(photo: photo)
    }
    .onAppear {
      localUpvotes = photo.upvotes
      localDownvotes = photo.downvotes
      if let userVote = photo.userVote {
          if userVote == "up" {
              voteSelection = .up
          }
          else if userVote == "down" {
              voteSelection = .down
          }
          else {
              voteSelection = .none
          }
      }
    }
  }
  
  func handleVote(type: VoteType) {
    let previousVote = voteSelection
    let newVote: VoteType = (previousVote == type) ? .none : type
    
    if previousVote == .up {
        localUpvotes -= 1
    }
      else if previousVote == .down {
          localDownvotes -= 1
      }
    
      if newVote == .up {
          localUpvotes += 1
      }
      else if newVote == .down {
          localDownvotes += 1
      }
    
    voteSelection = newVote
    
    Task {
      do {
        let apiVoteType: String
        switch newVote {
        case .up: apiVoteType = "up"
        case .down: apiVoteType = "down"
        case .none: apiVoteType = "none"
        }
        
        let _ = try await HotspotsService.votePhoto(
          photoId: photo.id,
          voteType: apiVoteType
        )
      } catch {
        print("Vote failed: \(error)")
      }
    }
  }
}
