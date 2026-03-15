import Combine
import SwiftUI
import UIKit

@MainActor
final class MealCaptureViewModel: ObservableObject {
    enum Phase {
        case camera
        case uploading
        case review
        case error
    }

    struct ErrorState {
        enum Kind {
            case cameraPermissionDenied
            case cameraUnavailable
            case captureFailed
            case recognitionFailed
            case invalidRecognition
        }

        let kind: Kind
        let title: String
        let message: String
        let systemImage: String
    }

    @Published private(set) var phase: Phase = .camera
    @Published private(set) var capturedImage: UIImage?
    @Published private(set) var errorState: ErrorState?
    @Published private(set) var isCameraReady = false
    @Published private(set) var isCaptureInProgress = false
    @Published var draft = MealDraft(defaultDate: Date())

    let cameraController = CameraSessionController()

    private let store: MealLogStore
    private let recognitionService: any MealRecognitionService
    private var captureTask: Task<Void, Never>?
    private var hasPreparedCamera = false
    private var cancellables = Set<AnyCancellable>()

    init(store: MealLogStore, recognitionService: any MealRecognitionService) {
        self.store = store
        self.recognitionService = recognitionService

        cameraController.$isReadyToCapture
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.isCameraReady = $0
            }
            .store(in: &cancellables)

        cameraController.$isCapturing
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                self?.isCaptureInProgress = $0
            }
            .store(in: &cancellables)
    }

    func prepareCameraIfNeeded() async {
        guard phase == .camera || phase == .error else { return }

        errorState = nil

        do {
            try await cameraController.prepareIfNeeded()
            hasPreparedCamera = true
            phase = .camera
        } catch let error as CameraSessionError {
            presentCameraError(error)
        } catch {
            presentCameraError(.configurationFailed)
        }
    }

    func captureMeal() {
        guard phase == .camera, isCameraReady, !isCaptureInProgress else { return }

        captureTask?.cancel()
        captureTask = Task { [weak self] in
            guard let self else { return }

            do {
                let image = try await self.captureImage()
                self.capturedImage = image
                self.phase = .uploading
                self.cameraController.stopSession()
                try await self.recognizeMeal(in: image)
            } catch is CancellationError {
                return
            } catch let error as CameraSessionError {
                self.presentCameraError(error)
            } catch {
                self.presentRecognitionError(error)
            }
        }
    }

    func retryRecognition() {
        guard let capturedImage else {
            restartCamera()
            return
        }

        captureTask?.cancel()
        captureTask = Task { [weak self] in
            guard let self else { return }

            self.errorState = nil
            self.phase = .uploading

            do {
                try await self.recognizeMeal(in: capturedImage)
            } catch is CancellationError {
                return
            } catch {
                self.presentRecognitionError(error)
            }
        }
    }

    func restartCamera() {
        captureTask?.cancel()
        captureTask = nil
        capturedImage = nil
        errorState = nil
        draft = MealDraft(defaultDate: Date())
        phase = .camera

        Task {
            await prepareCameraIfNeeded()
        }
    }

    func saveRecognizedMeal() {
        guard draft.canSave else { return }

        store.add(draft.mealRecord, to: draft.recordedAt)
    }

    func handleDisappear() {
        captureTask?.cancel()
        captureTask = nil
        cameraController.stopSession()
    }

    private func captureImage() async throws -> UIImage {
        try await withCheckedThrowingContinuation { continuation in
            cameraController.capturePhoto { result in
                continuation.resume(with: result)
            }
        }
    }

    private func recognizeMeal(in image: UIImage) async throws {
        guard let imageData = image.jpegData(compressionQuality: 0.84) else {
            throw MealRecognitionServiceError.invalidImage
        }

        let request = MealRecognitionRequest(
            imageData: imageData,
            capturedAt: Date()
        )

        let result = try await recognitionService.recognizeMeal(from: request)
        try Task.checkCancellation()

        if result.title?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true,
           result.ingredients.isEmpty,
           result.nutrition.calories == nil,
           result.nutrition.carbs == nil,
           result.nutrition.fat == nil,
           result.nutrition.protein == nil {
            throw MealRecognitionServiceError.invalidResponse
        }

        draft = MealDraft(recognitionResult: result, fallbackDate: request.capturedAt)
        errorState = nil
        phase = .review
        captureTask = nil
    }

    private func presentCameraError(_ error: CameraSessionError) {
        cameraController.stopSession()

        switch error {
        case .unauthorized:
            errorState = ErrorState(
                kind: .cameraPermissionDenied,
                title: "Camera access is off",
                message: "Allow camera access in Settings so meals can be recognized from a photo.",
                systemImage: "camera.aperture"
            )
        case .cameraUnavailable:
            errorState = ErrorState(
                kind: .cameraUnavailable,
                title: "Camera unavailable",
                message: "NiceMeal could not find a usable rear camera on this device.",
                systemImage: "camera.metering.unknown"
            )
        case .configurationFailed, .captureFailed:
            errorState = ErrorState(
                kind: .captureFailed,
                title: "Capture interrupted",
                message: "The camera was not ready to take a clear meal photo. Try once more.",
                systemImage: "camera.badge.ellipsis"
            )
        }

        phase = .error
        captureTask = nil
    }

    private func presentRecognitionError(_ error: Error) {
        let kind: ErrorState.Kind
        let title: String
        let message: String

        if let recognitionError = error as? MealRecognitionServiceError,
           recognitionError == .invalidResponse {
            kind = .invalidRecognition
            title = "Recognition needs another pass"
            message = "The result came back incomplete. You can try again or retake the meal photo."
        } else {
            kind = .recognitionFailed
            title = "Recognition did not finish"
            message = "The meal photo could not be analyzed this time. Try the upload again or retake the shot."
        }

        errorState = ErrorState(
            kind: kind,
            title: title,
            message: message,
            systemImage: "fork.knife.circle"
        )
        phase = .error
        captureTask = nil
    }
}
