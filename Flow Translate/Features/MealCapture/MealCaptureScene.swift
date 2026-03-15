import SwiftUI

struct MealCaptureScene: View {
    @Environment(\.dismiss) private var dismiss

    @StateObject private var viewModel: MealCaptureViewModel

    init(store: MealLogStore, recognitionService: any MealRecognitionService) {
        _viewModel = StateObject(
            wrappedValue: MealCaptureViewModel(
                store: store,
                recognitionService: recognitionService
            )
        )
    }

    var body: some View {
        ZStack {
            switch viewModel.phase {
            case .camera:
                cameraContent
            case .uploading:
                uploadingContent
            case .review:
                reviewContent
            case .error:
                errorContent
            }
        }
        .background(backgroundLayer)
        .task {
            await viewModel.prepareCameraIfNeeded()
        }
        .onDisappear {
            viewModel.handleDisappear()
        }
    }

    private var backgroundLayer: some View {
        Group {
            if viewModel.phase == .camera {
                CameraPreviewView(session: viewModel.cameraController.session)
                    .ignoresSafeArea()
                    .overlay {
                        LinearGradient(
                            colors: [
                                .black.opacity(0.44),
                                .black.opacity(0.08),
                                .black.opacity(0.54)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea()
                    }
            } else if let image = viewModel.capturedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .overlay {
                        Rectangle()
                            .fill(.black.opacity(viewModel.phase == .review ? 0.12 : 0.42))
                            .ignoresSafeArea()
                    }
            } else {
                NiceMealColor.canvas.ignoresSafeArea()
            }
        }
    }

    private var cameraContent: some View {
        VStack(spacing: 0) {
            topChrome
                .padding(.horizontal, 20)
                .padding(.top, 12)

            Spacer(minLength: 24)

            CaptureGuideFrame()
                .padding(.horizontal, 26)

            Spacer(minLength: 24)

            captureDock
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
        }
    }

    private var uploadingContent: some View {
        VStack(spacing: 0) {
            topActionRow(showRetake: true)
                .padding(.horizontal, 20)
                .padding(.top, 12)

            Spacer()

            NiceMealCardSurface(cornerRadius: 30, fill: NiceMealColor.elevated.opacity(0.96), shadowOpacity: 0.12) {
                VStack(alignment: .leading, spacing: 18) {
                    Label("Recognizing your meal", systemImage: "sparkles")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(NiceMealColor.accent)

                    Text("We are sending the photo for analysis and preparing calories, macros, and ingredient details.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    ProgressView()
                        .tint(NiceMealColor.accent)

                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(NiceMealColor.accent)

                        Text("You will be able to review everything before saving.")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(24)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
        }
    }

    private var reviewContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                topActionRow(showRetake: true)
                    .padding(.top, 12)

                reviewHeroCard

                NiceMealFormSectionCard(title: "Recognition Snapshot", spacing: 14) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Detected from your photo")
                            .font(.headline.weight(.semibold))

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(viewModel.draft.mealRecord.ingredients) { ingredient in
                                    NiceMealIngredientChip(ingredient: ingredient)
                                }
                            }
                        }

                        Text("Review the detected name, nutrition, and ingredients below before saving it to your meal log.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                MealDraftEditorSections(draft: $viewModel.draft, showsPreview: true)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 140)
        }
        .background(NiceMealColor.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            saveDock
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 12)
                .background(.clear)
        }
    }

    private var errorContent: some View {
        VStack(spacing: 0) {
            topActionRow(showRetake: errorNeedsRetake)
                .padding(.horizontal, 20)
                .padding(.top, 12)

            Spacer(minLength: 24)

            NiceMealCardSurface(cornerRadius: 30, fill: NiceMealColor.elevated.opacity(0.96), shadowOpacity: 0.12) {
                VStack(alignment: .leading, spacing: 18) {
                    Image(systemName: viewModel.errorState?.systemImage ?? "exclamationmark.triangle.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(NiceMealColor.accent)

                    Text(viewModel.errorState?.title ?? "Something went wrong")
                        .font(.title3.weight(.bold))

                    Text(viewModel.errorState?.message ?? "Please try again.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    errorActionButtons
                }
                .padding(24)
            }
            .padding(.horizontal, 20)

            Spacer()
        }
    }

    private var topChrome: some View {
        VStack(alignment: .leading, spacing: 16) {
            topActionRow(showRetake: false)

            HStack(spacing: 10) {
                Image(systemName: "camera.aperture")
                    .foregroundStyle(NiceMealColor.accent)

                Text("Center the meal inside the frame")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                Capsule(style: .continuous)
                    .fill(NiceMealColor.elevated.opacity(0.92))
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
            )
        }
    }

    private func topActionRow(showRetake: Bool) -> some View {
        HStack(spacing: 12) {
            chromeCircleButton(systemImage: "xmark") {
                dismiss()
            }

            Spacer(minLength: 12)

            if showRetake {
                Button("Retake") {
                    viewModel.restartCamera()
                }
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule(style: .continuous)
                        .fill(NiceMealColor.elevated.opacity(0.92))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
                )
            }
        }
    }

    private func chromeCircleButton(systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
                .frame(width: 42, height: 42)
                .background(
                    Circle()
                        .fill(NiceMealColor.elevated.opacity(0.92))
                )
                .overlay(
                    Circle()
                        .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private var captureDock: some View {
        NiceMealCardSurface(cornerRadius: 32, fill: NiceMealColor.elevated.opacity(0.96), shadowOpacity: 0.16) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Food Camera")
                            .font(.title3.weight(.bold))

                        Text("Snap once and we will return the meal name, macros, and key ingredients.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)

                    Label("Live", systemImage: "sparkles")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            Capsule(style: .continuous)
                                .fill(NiceMealColor.accentSoft)
                        )
                        .foregroundStyle(NiceMealColor.accent)
                }

                HStack {
                    Spacer(minLength: 0)

                    CaptureShutterButton(isBusy: viewModel.cameraController.isCapturing) {
                        viewModel.captureMeal()
                    }

                    Spacer(minLength: 0)
                }
            }
            .padding(22)
        }
    }

    private var reviewHeroCard: some View {
        NiceMealCardSurface(cornerRadius: NiceMealRadius.hero, shadowOpacity: 0.05) {
            VStack(alignment: .leading, spacing: 16) {
                if let image = viewModel.capturedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 220)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                }

                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(viewModel.draft.mealRecord.category.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(NiceMealColor.accent)

                        Text(viewModel.draft.mealRecord.title)
                            .font(.title2.weight(.bold))
                            .lineLimit(2)
                    }

                    Spacer(minLength: 0)

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(viewModel.draft.mealRecord.calories)")
                            .font(.title2.weight(.bold))
                            .monospacedDigit()

                        Text("kcal")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(20)
        }
    }

    private var saveDock: some View {
        NiceMealCardSurface(cornerRadius: 28, fill: NiceMealColor.elevated.opacity(0.98), shadowOpacity: 0.08) {
            HStack(spacing: 12) {
                Button("Retake") {
                    viewModel.restartCamera()
                }
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(NiceMealColor.surfacePrimary)
                )

                Button {
                    viewModel.saveRecognizedMeal()
                    dismiss()
                } label: {
                    Text("Save Meal")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(NiceMealColor.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(viewModel.draft.canSave ? NiceMealColor.accent : NiceMealColor.accent.opacity(0.45))
                        )
                }
                .disabled(!viewModel.draft.canSave)
            }
            .padding(16)
        }
    }

    @ViewBuilder
    private var errorActionButtons: some View {
        if let errorState = viewModel.errorState {
            switch errorState.kind {
            case .cameraPermissionDenied:
                VStack(spacing: 12) {
                    primaryCapsuleButton(title: "Open Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }

                    secondaryCapsuleButton(title: "Close") {
                        dismiss()
                    }
                }

            case .cameraUnavailable, .captureFailed:
                VStack(spacing: 12) {
                    primaryCapsuleButton(title: "Try Camera Again") {
                        viewModel.restartCamera()
                    }

                    secondaryCapsuleButton(title: "Close") {
                        dismiss()
                    }
                }

            case .recognitionFailed, .invalidRecognition:
                VStack(spacing: 12) {
                    primaryCapsuleButton(title: "Retry Recognition") {
                        viewModel.retryRecognition()
                    }

                    secondaryCapsuleButton(title: "Retake Photo") {
                        viewModel.restartCamera()
                    }
                }
            }
        }
    }

    private func primaryCapsuleButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(NiceMealColor.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(NiceMealColor.accent)
                )
        }
        .buttonStyle(.plain)
    }

    private func secondaryCapsuleButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(NiceMealColor.surfacePrimary)
                )
        }
        .buttonStyle(.plain)
    }

    private var errorNeedsRetake: Bool {
        switch viewModel.errorState?.kind {
        case .recognitionFailed, .invalidRecognition:
            return true
        default:
            return false
        }
    }
}

private struct CaptureGuideFrame: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .strokeBorder(.white.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [14, 10]))
                .frame(maxWidth: .infinity)
                .aspectRatio(0.82, contentMode: .fit)
                .overlay {
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .stroke(.white.opacity(0.12), lineWidth: 18)
                        .padding(-14)
                }

            VStack(spacing: 10) {
                Image(systemName: "viewfinder")
                    .font(.system(size: 24, weight: .semibold))

                Text("Try to include the full plate and keep hands outside the frame.")
                    .font(.subheadline.weight(.medium))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 220)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 24)
        }
    }
}

private struct CaptureShutterButton: View {
    let isBusy: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(NiceMealColor.accentSoft)
                    .frame(width: 86, height: 86)

                Circle()
                    .stroke(NiceMealColor.accent, lineWidth: 3)
                    .frame(width: 72, height: 72)

                if isBusy {
                    ProgressView()
                        .tint(NiceMealColor.accent)
                } else {
                    Circle()
                        .fill(NiceMealColor.accent)
                        .frame(width: 58, height: 58)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(isBusy)
        .accessibilityLabel("Capture meal")
    }
}
