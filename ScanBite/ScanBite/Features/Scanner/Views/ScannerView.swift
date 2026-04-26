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

                // Overlay UI
                VStack {
                    Spacer()

                    // Scan button
                    ScanButton(
                        isScanning: viewModel.scanState == .scanning || viewModel.scanState == .processing
                    ) {
                        Task {
                            await viewModel.captureAndScan()
                        }
                    }
                    .padding(.bottom, AppSpacing.xxl)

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
            .onChange(of: viewModel.scanState) { oldValue, newValue in
                if case .completed = newValue {
                    navigateToResult = true
                }
            }
            .navigationDestination(isPresented: $navigateToResult) {
                if let result = viewModel.currentResult {
                    ResultView(result: result) {
                        viewModel.reset()
                        navigateToResult = false
                    }
                }
            }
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
