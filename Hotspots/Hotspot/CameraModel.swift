//
//  CameraModel.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/16/25.
//

//idk dawg
import SwiftUI
import AVFoundation
import Observation

@Observable
class CameraModel: NSObject {
  let session = AVCaptureSession()
  private let output = AVCapturePhotoOutput()
  private var captureCompletion: ((UIImage?) -> Void)?
  
  func checkPermissions() {
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized:
      setup()
    case .notDetermined:
      AVCaptureDevice.requestAccess(for: .video) { granted in
        if granted { self.setup() }
      }
    default:
      break
    }
  }
  
  private func setup() {
    do {
      session.beginConfiguration()
      guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
            let input = try? AVCaptureDeviceInput(device: device) else { return }
      
      if session.canAddInput(input) { session.addInput(input) }
      if session.canAddOutput(output) { session.addOutput(output) }
      
      session.commitConfiguration()
      
      DispatchQueue.global(qos: .background).async {
        self.session.startRunning()
      }
    }
  }
  
  func stopSession() {
    DispatchQueue.global(qos: .background).async {
      if self.session.isRunning {
        self.session.stopRunning()
      }
    }
  }
  
  func capturePhoto(completion: @escaping (UIImage?) -> Void) {
    self.captureCompletion = completion
    output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
  }
}

extension CameraModel: AVCapturePhotoCaptureDelegate {
  func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
    if let data = photo.fileDataRepresentation(), let image = UIImage(data: data) {
      captureCompletion?(image)
    } else {
      captureCompletion?(nil)
    }
  }
}

struct CameraPreview: UIViewRepresentable {
  let session: AVCaptureSession
  
  func makeUIView(context: Context) -> UIView {
    let view = UIView(frame: UIScreen.main.bounds)
    let layer = AVCaptureVideoPreviewLayer(session: session)
    layer.videoGravity = .resizeAspectFill
    layer.frame = view.frame
    view.layer.addSublayer(layer)
    return view
  }
  
  func updateUIView(_ uiView: UIView, context: Context) {}
}
