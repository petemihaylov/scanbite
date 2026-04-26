import AVFoundation
import UIKit
import Observation

protocol CameraServiceProtocol {
    func requestPermission() async -> Bool
    func startSession() throws
    func stopSession()
    func capturePhoto() async throws -> UIImage
    func getLatestFrame() -> UIImage?
    func startVideoFrameCapture(onFrame: @escaping (UIImage) -> Void)
    func stopVideoFrameCapture()
    var captureSession: AVCaptureSession? { get }
}

@Observable
final class CameraService: NSObject, CameraServiceProtocol {
    var isAuthorized: Bool = false
    private(set) var captureSession: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?
    private var videoOutput: AVCaptureVideoDataOutput?
    private var photoContinuation: CheckedContinuation<UIImage, Error>?

    // Video frame capture
    private var latestFrame: UIImage?
    private var frameHandler: ((UIImage) -> Void)?

    override init() {
        super.init()
    }

    func requestPermission() async -> Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .video)

        switch status {
        case .authorized:
            isAuthorized = true
            return true
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            isAuthorized = granted
            return granted
        default:
            isAuthorized = false
            return false
        }
    }

    func startSession() throws {
        guard isAuthorized else {
            throw CameraError.unauthorized
        }

        let session = AVCaptureSession()
        session.sessionPreset = .high

        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice),
              session.canAddInput(videoInput) else {
            throw CameraError.sessionSetupFailed
        }

        session.addInput(videoInput)

        // Setup video output for frame capture (silent)
        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        videoOutput.alwaysDiscardsLateVideoFrames = true

        let videoQueue = DispatchQueue(label: "com.scanbite.videoQueue")
        videoOutput.setSampleBufferDelegate(self, queue: videoQueue)

        guard session.canAddOutput(videoOutput) else {
            throw CameraError.sessionSetupFailed
        }

        session.addOutput(videoOutput)
        self.videoOutput = videoOutput

        // Keep photo output for manual capture if needed
        let photoOutput = AVCapturePhotoOutput()
        if session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)
            self.photoOutput = photoOutput
        }

        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
        }

        self.captureSession = session
    }

    func stopSession() {
        captureSession?.stopRunning()
        captureSession = nil
        stopVideoFrameCapture()
    }

    func capturePhoto() async throws -> UIImage {
        // For backwards compatibility - return latest frame
        if let frame = latestFrame {
            return frame
        }

        // Fallback to photo capture if needed
        guard let photoOutput = photoOutput else {
            throw CameraError.captureFailed
        }

        return try await withCheckedThrowingContinuation { continuation in
            self.photoContinuation = continuation

            let settings = AVCapturePhotoSettings()
            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    func getLatestFrame() -> UIImage? {
        return latestFrame
    }

    func startVideoFrameCapture(onFrame: @escaping (UIImage) -> Void) {
        self.frameHandler = onFrame
    }

    func stopVideoFrameCapture() {
        self.frameHandler = nil
        self.latestFrame = nil
    }
}

extension CameraService: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            photoContinuation?.resume(throwing: error)
            photoContinuation = nil
            return
        }

        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            photoContinuation?.resume(throwing: CameraError.captureFailed)
            photoContinuation = nil
            return
        }

        photoContinuation?.resume(returning: image)
        photoContinuation = nil
    }
}

extension CameraService: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()

        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return }

        let image = UIImage(cgImage: cgImage)

        // Store latest frame
        self.latestFrame = image

        // Call frame handler if set
        DispatchQueue.main.async { [weak self] in
            self?.frameHandler?(image)
        }
    }
}
