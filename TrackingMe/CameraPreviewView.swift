//
//  CameraPreviewView.swift
//  TrackingMe
//
//  Created by Fahrettin Gölcük on 27.03.2026.
//

import SwiftUI
import AVFoundation
import Vision

struct CameraPreviewView: NSViewRepresentable {
  let manager: FaceDetectionManager
  
  func makeNSView(context: Context) -> CameraOverlayView {
    let view = CameraOverlayView()
    view.setup(manager: manager)
    return view
  }
  
  func updateNSView(_ nsView: CameraOverlayView, context: Context) {}
}

class CameraOverlayView: NSView {
  private var previewLayer: AVCaptureVideoPreviewLayer?
  private var faceBoxLayer = CAShapeLayer()
  
  func setup(manager: FaceDetectionManager) {
    wantsLayer = true
    
    if let session = manager.captureSession {
      let preview = AVCaptureVideoPreviewLayer(session: session)
      preview.videoGravity = .resizeAspectFill
      preview.frame = bounds
      layer?.addSublayer(preview)
      previewLayer = preview
    }

    faceBoxLayer.fillColor = NSColor.clear.cgColor
    faceBoxLayer.strokeColor = NSColor.systemGreen.cgColor
    faceBoxLayer.lineWidth = 2
    layer?.addSublayer(faceBoxLayer)
    
    manager.onFaceRectsUpdated = { [weak self] rects in
      DispatchQueue.main.async {
        self?.drawFaceBoxes(rects)
      }
    }
  }
  
  override func layout() {
    super.layout()
    previewLayer?.frame = bounds
    faceBoxLayer.frame = bounds
  }
  
  private func drawFaceBoxes(_ rects: [CGRect]) {
    let path = CGMutablePath()
    
    for rect in rects {
      let converted = CGRect(
        x: rect.origin.x * bounds.width,
        y: ((1 - rect.origin.y - rect.height) * bounds.height) - 16,
        width: rect.width * bounds.width,
        height: rect.height * bounds.height
      )
      path.addRect(converted)
    }
    
    faceBoxLayer.path = path
  }
}
