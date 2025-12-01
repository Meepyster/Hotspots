//
//  CameraView.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/16/25.
//

import SwiftUI

struct CameraView: View {
  @Binding var image: UIImage?
  var onCancel: () -> Void
  
  @State private var cameraModel = CameraModel()
  
  var body: some View {
    ZStack {
      CameraPreview(session: cameraModel.session)
        .ignoresSafeArea()
        .onAppear { cameraModel.checkPermissions() }
        .onDisappear { cameraModel.stopSession() }
      
      VStack {
        Spacer()
        Text("Capture A Hotspot!")
          .foregroundStyle(.white)
          .fontWeight(.medium)
          .padding(.bottom, 20)
          .shadow(radius: 2)
        
        HStack {
          Button("Cancel") { onCancel() }
            .foregroundStyle(.white)
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(8)
          
          Spacer()
          
          Button {
            cameraModel.capturePhoto { capturedImage in
              if let img = capturedImage {
                self.image = img
              }
            }
          } label: {
            Circle()
              .strokeBorder(.white, lineWidth: 3)
              .frame(width: 70, height: 70)
              .background(Circle().fill(.white.opacity(0.8)))
          }
          
          Spacer()
          Spacer().frame(width: 80)
        }
        .padding(.bottom, 40)
        .padding(.horizontal)
      }
    }
  }
}
