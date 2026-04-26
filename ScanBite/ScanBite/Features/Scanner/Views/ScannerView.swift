import SwiftUI

struct ScannerView: View {
    @State private var viewModel: ScannerViewModel
    @State private var navigateToResult: Bool = false

    init(viewModel: ScannerViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Camera preview
                if let session = viewModel.cameraService.captureSession {
                    CameraPreviewLayer(session: session)
                        .ignoresSafeArea()
                } else {
                    Color.black
                        .ignoresSafeArea()
                }

                // Real-time detection overlay
                VStack {
                    // Top: Detected ingredients list
                    if !viewModel.detectedIngredients.isEmpty {
                        VStack(alignment: .leading, spacing: AppSpacing.sm) {
                            Text("Detected Ingredients")
                                .font(AppFonts.headline)
                                .foregroundColor(.white)

                            ForEach(viewModel.detectedIngredients.prefix(5)) { ingredient in
                                HStack(spacing: AppSpacing.sm) {
                                    Circle()
                                        .fill(colorForIngredient(ingredient))
                                        .frame(width: 8, height: 8)

                                    // Highlight matched keyword in ingredient name
                                    if let match = viewModel.detectedMatches.first(where: { $0.ingredient.id == ingredient.id }) {
                                        highlightedText(for: ingredient.name, keyword: match.matchedKeyword, color: colorForIngredient(ingredient))
                                    } else {
                                        Text(ingredient.name)
                                            .font(AppFonts.body)
                                            .foregroundColor(.white)
                                    }
                                }
                            }

                            if viewModel.detectedIngredients.count > 5 {
                                Text("+ \(viewModel.detectedIngredients.count - 5) more")
                                    .font(AppFonts.caption)
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(AppCornerRadius.medium)
                        .padding()
                    }

                    Spacer()

                    // Bottom: Status and action button
                    VStack(spacing: AppSpacing.md) {
                        // Real-time status indicator
                        if viewModel.isScanning {
                            HStack(spacing: AppSpacing.sm) {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                Text("Scanning...")
                                    .font(AppFonts.caption)
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, AppSpacing.md)
                            .padding(.vertical, AppSpacing.sm)
                            .background(.ultraThinMaterial)
                            .cornerRadius(AppCornerRadius.small)
                        }

                        // Matches status
                        if !viewModel.detectedMatches.isEmpty {
                            let unsafeCount = viewModel.detectedMatches.filter { $0.severity == .unsafe }.count
                            let warningCount = viewModel.detectedMatches.filter { $0.severity == .warning }.count

                            HStack(spacing: AppSpacing.md) {
                                if unsafeCount > 0 {
                                    Label("\(unsafeCount) Allergen\(unsafeCount == 1 ? "" : "s")", systemImage: "exclamationmark.triangle.fill")
                                        .font(AppFonts.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, AppSpacing.md)
                                        .padding(.vertical, AppSpacing.sm)
                                        .background(AppColors.danger)
                                        .cornerRadius(AppCornerRadius.small)
                                }

                                if warningCount > 0 {
                                    Label("\(warningCount) Warning\(warningCount == 1 ? "" : "s")", systemImage: "exclamationmark.circle.fill")
                                        .font(AppFonts.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, AppSpacing.md)
                                        .padding(.vertical, AppSpacing.sm)
                                        .background(AppColors.warning)
                                        .cornerRadius(AppCornerRadius.small)
                                }
                            }
                        }

                        // View full results button
                        if !viewModel.detectedIngredients.isEmpty {
                            PrimaryButton(title: "View Full Results") {
                                viewModel.viewFullResults()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, AppSpacing.lg)

                    // Error message
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(AppFonts.caption)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.red.opacity(0.8))
                            .cornerRadius(AppCornerRadius.small)
                            .padding()
                    }
                }
            }
            .navigationTitle("Scan Product")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.startCamera()
            }
            .onAppear {
                // Resume scanning when returning from result view
                if !viewModel.isScanning && viewModel.cameraService.captureSession != nil {
                    viewModel.startRealtimeScanning()
                }
            }
            .onChange(of: viewModel.scanState) { oldValue, newValue in
                if case .completed = newValue {
                    navigateToResult = true
                }
            }
            .navigationDestination(isPresented: $navigateToResult) {
                if let result = viewModel.currentResult {
                    ResultView(result: result) {
                        navigateToResult = false
                        viewModel.reset()
                    }
                }
            }
            .onDisappear {
                viewModel.stopRealtimeScanning()
            }
        }
    }

    private func colorForIngredient(_ ingredient: Ingredient) -> Color {
        let isMatched = viewModel.detectedMatches.contains { $0.ingredient.id == ingredient.id }
        if !isMatched { return AppColors.success }

        let match = viewModel.detectedMatches.first { $0.ingredient.id == ingredient.id }
        switch match?.severity {
        case .unsafe:
            return AppColors.danger
        case .warning:
            return AppColors.warning
        default:
            return AppColors.success
        }
    }

    private func highlightedText(for text: String, keyword: String, color: Color) -> Text {
        let lowercasedText = text.lowercased()
        let lowercasedKeyword = keyword.lowercased()

        if let range = lowercasedText.range(of: lowercasedKeyword) {
            let startIndex = text.index(text.startIndex, offsetBy: lowercasedText.distance(from: lowercasedText.startIndex, to: range.lowerBound))
            let endIndex = text.index(text.startIndex, offsetBy: lowercasedText.distance(from: lowercasedText.startIndex, to: range.upperBound))

            let before = String(text[text.startIndex..<startIndex])
            let matched = String(text[startIndex..<endIndex])
            let after = String(text[endIndex...])

            return Text(before)
                .foregroundColor(.white)
                .font(AppFonts.body)
            + Text(matched)
                .foregroundColor(color)
                .font(AppFonts.body)
                .bold()
                .underline()
            + Text(after)
                .foregroundColor(.white)
                .font(AppFonts.body)
        } else {
            return Text(text)
                .foregroundColor(.white)
                .font(AppFonts.body)
        }
    }
}

#Preview {
    let cameraService = CameraService()
    let ocrService = VisionOCRService()
    let parser = IngredientParser()
    let builder = ScanResultBuilder()

    let viewModel = ScannerViewModel(
        cameraService: cameraService,
        ocrService: ocrService,
        parser: parser,
        resultBuilder: builder,
        activeWordGroups: BuiltInWordGroups.all
    )

    return ScannerView(viewModel: viewModel)
}
