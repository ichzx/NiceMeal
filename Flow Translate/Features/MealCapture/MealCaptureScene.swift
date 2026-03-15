import SwiftUI

struct MealCaptureScene: View {
    private enum ReviewSheetAction {
        case closeCapture
        case retake
        case save
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @StateObject private var viewModel: MealCaptureViewModel
    @State private var shutterFlashOpacity = 0.0
    @State private var isReviewSheetPresented = false
    @State private var pendingReviewSheetAction: ReviewSheetAction?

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
            backgroundLayer

            if viewModel.phase == .camera || viewModel.phase == .uploading {
                cameraContent
                    .opacity(viewModel.phase == .camera ? 1 : 0)
                    .offset(y: viewModel.phase == .camera || reduceMotion ? 0 : -14)
                    .scaleEffect(viewModel.phase == .camera || reduceMotion ? 1 : 0.985)
                    .allowsHitTesting(viewModel.phase == .camera)
            }

            if viewModel.phase == .uploading {
                uploadingContent
                    .transition(chromeCardTransition)
            }

            if viewModel.phase == .error {
                errorContent
                    .transition(screenTransition)
            }

            shutterFlashOverlay
        }
        .animation(sceneTransitionAnimation, value: viewModel.phase)
        .animation(sceneTransitionAnimation, value: viewModel.capturedImage != nil)
        .sheet(
            isPresented: $isReviewSheetPresented,
            onDismiss: handleReviewSheetDismissed
        ) {
            reviewSheetContent
        }
        .task {
            await viewModel.prepareCameraIfNeeded()
        }
        .onChange(of: viewModel.phase) { _, newPhase in
            switch newPhase {
            case .review:
                pendingReviewSheetAction = nil
                isReviewSheetPresented = true
            case .camera, .uploading, .error:
                isReviewSheetPresented = false
            }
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
                    .scaleEffect(viewModel.phase == .uploading && !reduceMotion ? 1.015 : 1)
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

            Spacer(minLength: 36)

            CaptureGuideFrame()
                .padding(.horizontal, 26)

            Spacer(minLength: 36)

            captureDock
                .padding(.bottom, 20)
        }
    }

    private var uploadingContent: some View {
        VStack(spacing: 0) {
            topActionRow()
                .padding(.horizontal, 20)
                .padding(.top, 12)

            Spacer(minLength: 0)

            RecognitionFullscreenStatus(image: viewModel.capturedImage)
                .padding(.horizontal, 28)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var reviewSheetContent: some View {
        NavigationStack {
            Form {
                Section("Food Name") {
                    TextField("Meal title", text: $viewModel.draft.title, axis: .vertical)
                        .textInputAutocapitalization(.words)
                        .lineLimit(1...3)
                }

                Section("Category") {
                    Picker("Category", selection: $viewModel.draft.category) {
                        ForEach(MealCategory.allCases) { category in
                            Text(category.title).tag(category)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Date & Time") {
                    DatePicker(
                        "Date",
                        selection: $viewModel.draft.recordedAt,
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Time",
                        selection: $viewModel.draft.recordedAt,
                        displayedComponents: .hourAndMinute
                    )
                }

                Section("Nutrition") {
                    NiceMealNumberFieldRow(title: "Calories", value: $viewModel.draft.calories, unit: "kcal")
                    NiceMealNumberFieldRow(title: "Carbs", value: $viewModel.draft.carbs, unit: "g")
                    NiceMealNumberFieldRow(title: "Fat", value: $viewModel.draft.fat, unit: "g")
                    NiceMealNumberFieldRow(title: "Protein", value: $viewModel.draft.protein, unit: "g")
                }

                Section("Recognized Ingredients") {
                    TextField("Comma separated ingredients", text: $viewModel.draft.ingredientsText, axis: .vertical)
                        .lineLimit(2...5)

                    if !viewModel.draft.mealRecord.ingredients.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(viewModel.draft.mealRecord.ingredients) { ingredient in
                                    NiceMealIngredientChip(ingredient: ingredient)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle("Review Meal")
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        requestReviewSheetDismissal(.closeCapture)
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Close")
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Retake") {
                        requestReviewSheetDismissal(.retake)
                    }

                    Button("Save") {
                        requestReviewSheetDismissal(.save)
                    }
                    .fontWeight(.semibold)
                    .disabled(!viewModel.draft.canSave)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private var reviewContent: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    topActionRow()
                        .padding(.top)

                    reviewTitleCard
                    recognitionSnapshotCard
                    nutritionEditorCard
                    ingredientsEditorCard
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            saveDock
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 12)
        }
		.padding()
//        .frame(maxHeight: .infinity, alignment: .top)
        .background(NiceMealColor.canvas.ignoresSafeArea())
    }

    private func requestReviewSheetDismissal(_ action: ReviewSheetAction) {
        pendingReviewSheetAction = action
        isReviewSheetPresented = false
    }

    private func handleReviewSheetDismissed() {
        let action = pendingReviewSheetAction
        pendingReviewSheetAction = nil

        switch action {
        case .closeCapture:
            dismiss()
        case .retake:
            viewModel.restartCamera()
        case .save:
            viewModel.saveRecognizedMeal()
            dismiss()
        case nil:
            if viewModel.phase == .review {
                dismiss()
            }
        }
    }

    private var reviewTitleCard: some View {
        NiceMealCardSurface(cornerRadius: NiceMealRadius.hero) {
            VStack(alignment: .leading, spacing: 18) {
                NiceMealSectionHeader(title: "Meal Details")

                VStack(alignment: .leading, spacing: 8) {
                    Text("Meal Title")
                        .font(.subheadline.weight(.medium))

                    TextField("Meal title", text: $viewModel.draft.title, axis: .vertical)
                        .font(.title3.weight(.semibold))
                        .textInputAutocapitalization(.words)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                                .fill(NiceMealColor.surfacePrimary)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                                .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
                        )
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Category")
                        .font(.subheadline.weight(.medium))

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ],
                        spacing: 10
                    ) {
                        ForEach(MealCategory.allCases) { category in
                            ReviewCategoryButton(
                                title: category.title,
                                isSelected: viewModel.draft.category == category
                            ) {
                                viewModel.draft.category = category
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    reviewPickerCard(title: "Date") {
                        DatePicker(
                            "Date",
                            selection: $viewModel.draft.recordedAt,
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        .datePickerStyle(.compact)
                    }

                    reviewPickerCard(title: "Time") {
                        DatePicker(
                            "Time",
                            selection: $viewModel.draft.recordedAt,
                            displayedComponents: .hourAndMinute
                        )
                        .labelsHidden()
                        .datePickerStyle(.compact)
                    }
                }
            }
            .padding(20)
        }
//        .frame(maxWidth: .infinity)
    }

    private var recognitionSnapshotCard: some View {
        NiceMealCardSurface(cornerRadius: NiceMealRadius.hero) {
            VStack(alignment: .leading, spacing: 14) {
                NiceMealSectionHeader(title: "Recognition Snapshot")

                Text("Detected from your photo")
                    .font(.headline.weight(.semibold))

                if viewModel.draft.mealRecord.ingredients.isEmpty {
                    Text("No ingredients were detected yet.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(viewModel.draft.mealRecord.ingredients) { ingredient in
                                NiceMealIngredientChip(ingredient: ingredient)
                            }
                        }
                    }
                }

                Text("Edit anything below before saving it to your meal log.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
        }
//        .frame(maxWidth: .infinity)
    }

    private var nutritionEditorCard: some View {
        NiceMealCardSurface(cornerRadius: NiceMealRadius.hero) {
            VStack(alignment: .leading, spacing: 18) {
                NiceMealSectionHeader(title: "Nutrition")

                ReviewAdjustmentRow(
                    title: "Calories",
                    subtitle: "Estimated energy",
                    tint: NiceMealColor.accent,
                    unit: "kcal",
                    step: 20,
                    range: 1...2400,
                    progress: min(CGFloat(viewModel.draft.calories) / 960, 1),
                    value: $viewModel.draft.calories
                )

                ReviewAdjustmentRow(
                    title: "Carbs",
                    subtitle: "Carbohydrates",
                    tint: NiceMealColor.macroCarbs,
                    unit: "g",
                    step: 2,
                    range: 0...240,
                    progress: viewModel.draft.macroShare(for: viewModel.draft.carbs),
                    value: $viewModel.draft.carbs
                )

                ReviewAdjustmentRow(
                    title: "Fat",
                    subtitle: "Fats",
                    tint: NiceMealColor.macroFat,
                    unit: "g",
                    step: 2,
                    range: 0...160,
                    progress: viewModel.draft.macroShare(for: viewModel.draft.fat),
                    value: $viewModel.draft.fat
                )

                ReviewAdjustmentRow(
                    title: "Protein",
                    subtitle: "Protein",
                    tint: NiceMealColor.macroProtein,
                    unit: "g",
                    step: 2,
                    range: 0...220,
                    progress: viewModel.draft.macroShare(for: viewModel.draft.protein),
                    value: $viewModel.draft.protein
                )
            }
            .padding(20)
        }
//        .frame(maxWidth: .infinity)
    }

    private var ingredientsEditorCard: some View {
        NiceMealCardSurface(cornerRadius: NiceMealRadius.hero) {
            VStack(alignment: .leading, spacing: 14) {
                NiceMealSectionHeader(title: "Ingredients")

                TextField("Comma separated ingredients", text: $viewModel.draft.ingredientsText, axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(3...6)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                            .fill(NiceMealColor.surfacePrimary)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                            .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
                    )

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(MealDraft.suggestedIngredients, id: \.self) { suggestion in
                            NiceMealSuggestionChip(title: suggestion) {
                                viewModel.draft.appendIngredientSuggestion(suggestion)
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
//        .frame(maxWidth: .infinity)
    }

    private func reviewPickerCard<PickerContent: View>(
        title: String,
        @ViewBuilder picker: () -> PickerContent
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.medium))

            ViewThatFits(in: .horizontal) {
                HStack {
                    picker()
                        .tint(NiceMealColor.accent)

                    Spacer(minLength: 0)
                }

                VStack(alignment: .leading, spacing: 0) {
                    picker()
                        .tint(NiceMealColor.accent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                    .fill(NiceMealColor.surfacePrimary)
            )
            .overlay(
                RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                    .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var errorContent: some View {
        VStack(spacing: 0) {
            topActionRow()
                .padding(.horizontal, 20)
                .padding(.top, 12)

            Spacer(minLength: 24)

            NiceMealCardSurface(
                cornerRadius: NiceMealRadius.hero,
                fill: overlayChromeFill,
                stroke: overlayChromeStroke
            ) {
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

    private var overlayChromeFill: Color {
        NiceMealColor.elevated.opacity(0.92)
    }

    private var overlayChromeStroke: Color {
        Color.white.opacity(0.10)
    }

    private var shutterFlashOverlay: some View {
        Rectangle()
            .fill(Color.white.opacity(0.18))
            .ignoresSafeArea()
            .opacity(shutterFlashOpacity)
            .blendMode(.screen)
            .allowsHitTesting(false)
    }

    private var sceneTransitionAnimation: Animation {
        reduceMotion
            ? .linear(duration: 0.01)
            : .timingCurve(0.22, 1, 0.36, 1, duration: 0.30)
    }

    private var chromeCardTransition: AnyTransition {
        reduceMotion
            ? .opacity
            : .modifier(
                active: LiftFadeModifier(offsetY: 24, scale: 0.985, opacity: 0),
                identity: LiftFadeModifier(offsetY: 0, scale: 1, opacity: 1)
            )
    }

    private var screenTransition: AnyTransition {
        reduceMotion
            ? .opacity
            : .modifier(
                active: LiftFadeModifier(offsetY: 18, scale: 0.992, opacity: 0),
                identity: LiftFadeModifier(offsetY: 0, scale: 1, opacity: 1)
            )
    }

    private var topChrome: some View {
        ZStack(alignment: .topLeading) {
            HStack {
                chromeCircleButton(systemImage: "xmark") {
                    dismiss()
                }

                Spacer(minLength: 0)
            }

            HStack {
                Spacer(minLength: 56)

                Text("Center the meal inside the frame")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        Capsule(style: .continuous)
                            .fill(overlayChromeFill)
                    )
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(overlayChromeStroke, lineWidth: 1)
                    )

                Spacer(minLength: 56)
            }
        }
        .frame(height: 44)
    }

    private func topActionRow() -> some View {
        HStack(spacing: 12) {
            chromeCircleButton(systemImage: "xmark") {
                dismiss()
            }

            Spacer(minLength: 12)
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
                        .fill(overlayChromeFill)
                )
                .overlay(
                    Circle()
                        .stroke(overlayChromeStroke, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private var captureDock: some View {
        HStack {
            Spacer(minLength: 0)

            CaptureShutterButton(
                isBusy: viewModel.isCaptureInProgress,
                isEnabled: viewModel.isCameraReady
            ) {
                handleCaptureAction()
            }

            Spacer(minLength: 0)
        }
    }

    private var saveDock: some View {
        NiceMealCardSurface(cornerRadius: NiceMealRadius.hero) {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    VStack(spacing: 12) {
                        retakeButton
                        saveButton
                    }
                } else {
                    HStack(spacing: 12) {
                        retakeButton
                        saveButton
                    }
                }
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity)
    }

    private var retakeButton: some View {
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
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
        )
    }

    private var saveButton: some View {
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
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(NiceMealColor.accentBorder, lineWidth: 1)
                )
        }
        .disabled(!viewModel.draft.canSave)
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
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(NiceMealColor.accentBorder, lineWidth: 1)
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
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func handleCaptureAction() {
        guard viewModel.phase == .camera, viewModel.isCameraReady, !viewModel.isCaptureInProgress else {
            return
        }

        triggerShutterFlash()
        viewModel.captureMeal()
    }

    private func triggerShutterFlash() {
        guard !reduceMotion else { return }

        withAnimation(.linear(duration: 0.08)) {
            shutterFlashOpacity = 1
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(90))

            withAnimation(.easeOut(duration: 0.22)) {
                shutterFlashOpacity = 0
            }
        }
    }
}

private struct LiftFadeModifier: ViewModifier {
    let offsetY: CGFloat
    let scale: CGFloat
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .opacity(opacity)
            .offset(y: offsetY)
            .scaleEffect(scale)
    }
}

private struct RecognitionFullscreenStatus: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let image: UIImage?

    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 28) {
            ZStack {
                if reduceMotion {
                    Circle()
                        .stroke(NiceMealColor.accent.opacity(0.22), lineWidth: 1.5)
                        .frame(width: 182, height: 182)
                } else {
                    PulseRing(size: 182, lineWidth: 1.4, delay: 0.0)
                    PulseRing(size: 182, lineWidth: 1.4, delay: 0.18)
                    PulseRing(size: 182, lineWidth: 1.4, delay: 0.36)
                }

                Circle()
                    .trim(from: 0.10, to: 0.76)
                    .stroke(
                        AngularGradient(
                            colors: [
                                NiceMealColor.accent.opacity(0.18),
                                NiceMealColor.accent.opacity(0.95),
                                NiceMealColor.accent.opacity(0.22)
                            ],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(width: 152, height: 152)
                    .rotationEffect(.degrees(isAnimating && !reduceMotion ? 360 : 0))
                    .animation(
                        reduceMotion
                            ? .linear(duration: 0.01)
                            : .linear(duration: 1.8).repeatForever(autoreverses: false),
                        value: isAnimating
                    )

                recognitionCenter
            }
            .frame(height: 220)

            VStack(spacing: 10) {
                Text("Recognizing meal")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)

                Text("Estimating calories, macros, and ingredients from the photo.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.72))
                    .frame(maxWidth: 280)
            }

            RecognitionDotRail()
        }
        .frame(maxWidth: .infinity)
        .task {
            guard !reduceMotion else { return }
            isAnimating = true
        }
    }

    @ViewBuilder
    private var recognitionCenter: some View {
        if let image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 116, height: 116)
                .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .stroke(Color.white.opacity(0.16), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.16), radius: 20, y: 10)
        } else {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(NiceMealColor.elevated.opacity(0.94))
                .frame(width: 116, height: 116)
                .overlay(
                    Image(systemName: "fork.knife")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(NiceMealColor.accent)
                )
        }
    }
}

private struct PulseRing: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let size: CGFloat
    let lineWidth: CGFloat
    let delay: Double

    @State private var isAnimating = false

    var body: some View {
        Circle()
            .stroke(NiceMealColor.accent.opacity(0.24), lineWidth: lineWidth)
            .frame(width: size, height: size)
            .scaleEffect(isAnimating ? 1.22 : 0.82)
            .opacity(isAnimating ? 0 : 0.85)
            .animation(
                reduceMotion
                    ? .linear(duration: 0.01)
                    : .timingCurve(0.22, 1, 0.36, 1, duration: 1.7)
                        .repeatForever(autoreverses: false)
                        .delay(delay),
                value: isAnimating
            )
            .task {
                guard !reduceMotion else { return }
                isAnimating = true
            }
    }
}

private struct RecognitionDotRail: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { index in
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(isAnimating && !reduceMotion ? 0.96 : 0.34))
                    .frame(width: isAnimating && !reduceMotion && index == 1 ? 26 : 10, height: 10)
                    .animation(
                        reduceMotion
                            ? .linear(duration: 0.01)
                            : .timingCurve(0.25, 1, 0.5, 1, duration: 0.85)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.12),
                        value: isAnimating
                    )
            }
        }
        .task {
            guard !reduceMotion else { return }
            isAnimating = true
        }
    }
}

private struct ReviewCategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? NiceMealColor.accent : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                        .fill(isSelected ? NiceMealColor.accentSoft : NiceMealColor.surfacePrimary)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: NiceMealRadius.card, style: .continuous)
                        .stroke(
                            isSelected ? NiceMealColor.accentBorder : NiceMealColor.strokeSubtle,
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

private struct ReviewAdjustmentRow: View {
    let title: String
    let subtitle: String
    let tint: Color
    let unit: String
    let step: Int
    let range: ClosedRange<Int>
    let progress: CGFloat
    @Binding var value: Int
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    titleBlock

                    Spacer(minLength: 0)

                    valueLabel
                }

                VStack(alignment: .leading, spacing: 8) {
                    titleBlock
                    valueLabel
                }
            }

            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: 12) {
                    meterRow

                    HStack(spacing: 12) {
                        adjustmentButton(systemImage: "minus", isEnabled: value > range.lowerBound) {
                            value = max(range.lowerBound, value - step)
                        }

                        adjustmentButton(systemImage: "plus", isEnabled: value < range.upperBound) {
                            value = min(range.upperBound, value + step)
                        }
                    }
                }
            } else {
                HStack(spacing: 12) {
                    adjustmentButton(systemImage: "minus", isEnabled: value > range.lowerBound) {
                        value = max(range.lowerBound, value - step)
                    }

                    meterRow

                    adjustmentButton(systemImage: "plus", isEnabled: value < range.upperBound) {
                        value = min(range.upperBound, value + step)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.headline.weight(.semibold))

            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var valueLabel: some View {
        Text("\(value)\(unit)")
            .font(.title3.weight(.bold))
            .monospacedDigit()
    }

    private var meterRow: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color(uiColor: .quaternarySystemFill))

                Capsule()
                    .fill(tint.opacity(0.92))
                    .frame(width: max(20, proxy.size.width * min(max(progress, 0), 1)))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 8)
    }

    private func adjustmentButton(
        systemImage: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.headline.weight(.bold))
                .foregroundStyle(isEnabled ? Color.primary : Color.secondary.opacity(0.5))
                .frame(width: 42, height: 42)
                .background(
                    Circle()
                        .fill(NiceMealColor.surfacePrimary)
                )
                .overlay(
                    Circle()
                        .stroke(NiceMealColor.strokeSubtle, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

private struct CaptureGuideFrame: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 34, style: .continuous)
            .strokeBorder(.white.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [14, 10]))
            .frame(maxWidth: .infinity)
            .aspectRatio(0.82, contentMode: .fit)
            .overlay {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .stroke(.white.opacity(0.12), lineWidth: 18)
                    .padding(-14)
            }
    }
}

private struct CaptureShutterButton: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let isBusy: Bool
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(NiceMealColor.accentSoft)
                    .frame(width: 86, height: 86)
                    .scaleEffect(isBusy && !reduceMotion ? 1.04 : 1)
                    .opacity(isBusy ? 0.78 : 1)

                Circle()
                    .stroke(NiceMealColor.accent, lineWidth: 3)
                    .frame(width: 72, height: 72)
                    .scaleEffect(isBusy && !reduceMotion ? 0.95 : 1)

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
        .opacity(isEnabled || isBusy ? 1 : 0.64)
        .disabled(isBusy || !isEnabled)
        .accessibilityLabel("Capture meal")
        .animation(
            reduceMotion
                ? .linear(duration: 0.01)
                : .timingCurve(0.25, 1, 0.5, 1, duration: 0.18),
            value: isBusy
        )
    }
}
