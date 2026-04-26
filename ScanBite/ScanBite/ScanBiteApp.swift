//
//  ScanBiteApp.swift
//  ScanBite
//
//  Created by petmih on 26/04/2026.
//

import SwiftUI

@main
struct ScanBiteApp: App {
    var body: some Scene {
        WindowGroup {
            ScannerView(
                viewModel: ScannerViewModel(
                    cameraService: CameraService(),
                    ocrService: VisionOCRService(),
                    parser: IngredientParser(),
                    resultBuilder: ScanResultBuilder(),
                    activeWordGroups: BuiltInWordGroups.all
                )
            )
        }
    }
}
