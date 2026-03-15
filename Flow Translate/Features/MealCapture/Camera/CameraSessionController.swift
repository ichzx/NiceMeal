@preconcurrency import AVFoundation
import Combine
import UIKit

enum CameraSessionError: LocalizedError {
    case unauthorized
    case cameraUnavailable
    case configurationFailed
    case captureFailed

    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Camera access is required to recognize meals from photos."
        case .cameraUnavailable:
            return "This device does not currently have an available rear camera."
        case .configurationFailed:
            return "The camera could not be prepared right now."
        case .captureFailed:
            return "The photo could not be captured."
        }
    }
}

final class CameraSessionController: NSObject, ObservableObject, @unchecked Sendable {
    let session = AVCaptureSession()

    @Published private(set) var isCapturing = false
    @Published private(set) var isReadyToCapture = false

    private let photoOutput = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "com.nicemeal.camera.session")
    private var isConfigured = false
    private var isCaptureInFlight = false
    private var captureHandler: ((Result<UIImage, Error>) -> Void)?

    func prepareIfNeeded() async throws {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            break
        case .notDetermined:
            let granted = await requestAccess()
            guard granted else {
                throw CameraSessionError.unauthorized
            }
        case .denied, .restricted:
            throw CameraSessionError.unauthorized
        @unknown default:
            throw CameraSessionError.unauthorized
        }

        if !isConfigured {
            try await configureSession()
        }

        startSession()
    }

    func startSession() {
        guard isConfigured else { return }

        sessionQueue.async { [self] in
            guard !session.isRunning else { return }
            session.startRunning()

            DispatchQueue.main.async {
                self.isReadyToCapture = self.session.isRunning
            }
        }
    }

    func stopSession() {
        DispatchQueue.main.async {
            self.isReadyToCapture = false
        }

        sessionQueue.async { [self] in
            guard session.isRunning else { return }
            session.stopRunning()
        }
    }

    func capturePhoto(completion: @escaping (Result<UIImage, Error>) -> Void) {
        sessionQueue.async { [self] in
            guard isConfigured else {
                DispatchQueue.main.async {
                    completion(.failure(CameraSessionError.configurationFailed))
                }
                return
            }

            guard !isCaptureInFlight else {
                DispatchQueue.main.async {
                    completion(.failure(CameraSessionError.captureFailed))
                }
                return
            }

            guard session.isRunning else {
                DispatchQueue.main.async {
                    completion(.failure(CameraSessionError.captureFailed))
                }
                return
            }

            isCaptureInFlight = true
            captureHandler = completion

            let settings = AVCapturePhotoSettings()
            settings.photoQualityPrioritization = photoOutput.maxPhotoQualityPrioritization

            DispatchQueue.main.async {
                self.isCapturing = true
            }

            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    private func requestAccess() async -> Bool {
        await withCheckedContinuation { continuation in
            AVCaptureDevice.requestAccess(for: .video) { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    private func configureSession() async throws {
        try await withCheckedThrowingContinuation { continuation in
            sessionQueue.async { [self] in
                do {
                    try configureSessionGraph()
                    isConfigured = true
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private func configureSessionGraph() throws {
        session.beginConfiguration()
        defer { session.commitConfiguration() }

        session.sessionPreset = .photo

        session.inputs.forEach { session.removeInput($0) }
        session.outputs.forEach { session.removeOutput($0) }

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            throw CameraSessionError.cameraUnavailable
        }

        let input = try AVCaptureDeviceInput(device: camera)

        guard session.canAddInput(input) else {
            throw CameraSessionError.configurationFailed
        }

        guard session.canAddOutput(photoOutput) else {
            throw CameraSessionError.configurationFailed
        }

        session.addInput(input)
        session.addOutput(photoOutput)
        photoOutput.maxPhotoQualityPrioritization = .quality
    }

    private func finishCapture(with result: Result<UIImage, Error>) {
        let handler = captureHandler
        captureHandler = nil
        isCaptureInFlight = false

        DispatchQueue.main.async {
            self.isCapturing = false
            handler?(result)
        }
    }
}

extension CameraSessionController: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        if let error {
            finishCapture(with: .failure(error))
            return
        }

        guard
            let data = photo.fileDataRepresentation(),
            let image = UIImage(data: data)
        else {
            finishCapture(with: .failure(CameraSessionError.captureFailed))
            return
        }

        finishCapture(with: .success(image))
    }
}
