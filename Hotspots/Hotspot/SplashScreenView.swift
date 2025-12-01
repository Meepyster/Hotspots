//
//  SplashScreen.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/11/25.
//

import SwiftUI

struct SplashScreenView: View {
  let turquoise = Color(red: 0/255, green: 206/255, blue: 209/255)
  let limeGreen = Color(red: 50/255, green: 205/255, blue: 50/255)

  let loadingQuotes = [
      "Connecting to server...",
      "We both know it blew up...",
      "Can I borrow your data bro...",
      "Miau Miau Miau Miau Miau...",
      "LetMeKnowdog.png...",
      "Random instagram reel joke or smth...",
      "Chat its cooked...",
      ""
    ]

  @State private var randomQuote = "Connecting to server..."
    
  var backgroundGradient: LinearGradient {
    LinearGradient(colors: [turquoise, limeGreen], startPoint: .topLeading, endPoint: .bottomTrailing)
  }

    var body: some View {
      VStack(spacing: 20) {
        Image(systemName: "personalhotspot")
          .font(.system(size: 60))
          .foregroundStyle(.white)
        Text("Hotspots")
          .font(.largeTitle)
          .fontWeight(.heavy)
          .foregroundStyle(.white)
        ProgressView().tint(.white).controlSize(.large)
        
        Text(randomQuote)
          .foregroundStyle(.white)
          .animation(.easeInOut, value: randomQuote)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .background(backgroundGradient)
      .ignoresSafeArea()
      .onAppear {
        if let quote = loadingQuotes.randomElement() {
          randomQuote = quote
        }
      }
   }
}
