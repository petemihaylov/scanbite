import SwiftUI

struct ScanButton: View {
    let isScanning: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(AppColors.primary)
                    .frame(width: 70, height: 70)
                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)

                if isScanning {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.2)
                } else {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                }
            }
        }
        .disabled(isScanning)
        .buttonStyle(BouncyButtonStyle())
    }
}

#Preview {
    VStack(spacing: 20) {
        ScanButton(isScanning: false) {
            print("Scan")
        }

        ScanButton(isScanning: true) {
            print("Scanning...")
        }
    }
}
