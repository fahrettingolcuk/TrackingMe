//
//  FaceDetectionManager.swift
//  TrackingMe
//
//  Created by Fahrettin Gölcük on 27.03.2026.
//

import AVFoundation
import Vision
import AppKit

class FaceDetectionManager: NSObject {
  var onFaceRectsUpdated: (([CGRect]) -> Void)?
  public var captureSession: AVCaptureSession?
  var onFaceAppeared: (() -> Void)?
  var onFaceDisappeared: (() -> Void)?
  
  private var faceVisible = false
  private var noFaceFrameCount = 0
  private let noFaceThreshold = 15
  
  func start() {
    checkCameraPermission()
  }
  
  private func checkCameraPermission() {
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized:
      setupCamera()
    case .notDetermined:
      AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
        if granted { self?.setupCamera() }
      }
    default:
      break
    }
  }
  
  private func setupCamera() {
    let session = AVCaptureSession()
    session.sessionPreset = .hd1280x720
    
    guard let device = AVCaptureDevice.default(for: .video),
          let input = try? AVCaptureDeviceInput(device: device) else { return }
    
    let output = AVCaptureVideoDataOutput()
    output.setSampleBufferDelegate(self, queue: DispatchQueue(label: "faceDetectionQueue"))
    
    session.addInput(input)
    session.addOutput(output)
    
    captureSession = session
    DispatchQueue.global(qos: .background).async {
      session.startRunning()
    }
  }
}

extension FaceDetectionManager: AVCaptureVideoDataOutputSampleBufferDelegate {
  func captureOutput(_ output: AVCaptureOutput,
                     didOutput sampleBuffer: CMSampleBuffer,
                     from connection: AVCaptureConnection) {
    guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
    
    let request = VNDetectFaceLandmarksRequest { [weak self] req, _ in
      guard let self else { return }
      let observations = req.results as? [VNFaceObservation] ?? []
      
      let eyeRects: [CGRect] = []
      var isLookingAtScreen = false
      for face in observations {
        print("🔍 yaw: \(String(describing: face.yaw)) pitch: \(String(describing: face.pitch))")
      }
      for face in observations {
        if let yaw = face.yaw {
          let yawDeg = abs(yaw.doubleValue * 180 / .pi)
          
          let faceSize = face.boundingBox.width
          
          isLookingAtScreen = yawDeg < 25 && faceSize > 0.1
          print("👀 Yaw: \(String(format: "%.1f", yawDeg))° FaceSize: \(String(format: "%.2f", faceSize)) → \(isLookingAtScreen ? "✅ Watching" : "❌ Not Watching")")
        } else {
          isLookingAtScreen = false
          print("⚠️ yaw nil")
        }
      }
      
      self.onFaceRectsUpdated?(eyeRects)
      
      if isLookingAtScreen {
        self.noFaceFrameCount = 0
        if !self.faceVisible {
          self.faceVisible = true
          self.onFaceAppeared?()
        }
      } else {
        self.noFaceFrameCount += 1
        if self.noFaceFrameCount >= self.noFaceThreshold && self.faceVisible {
          self.faceVisible = false
          self.onFaceDisappeared?()
        }
      }
    }
    
    let handler = VNImageRequestHandler(cvPixelBuffer: imageBuffer, options: [:])
    try? handler.perform([request])
  }

  private func eyeBoundingBox(points: [CGPoint], in faceBounds: CGRect) -> CGRect {
    guard !points.isEmpty else { return .zero }
    
    let xs = points.map { faceBounds.origin.x + $0.x * faceBounds.width }
    let ys = points.map { faceBounds.origin.y + $0.y * faceBounds.height }
    
    let minX = xs.min()!
    let maxX = xs.max()!
    let minY = ys.min()!
    let maxY = ys.max()!
    
    let padding: CGFloat = 0.02
    return CGRect(
      x: minX - padding,
      y: minY - padding,
      width: (maxX - minX) + padding * 2,
      height: (maxY - minY) + padding * 2
    )
  }
}
