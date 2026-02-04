import SwiftUI

struct JoystickView: View {
    @Binding var position: CGPoint

    @State private var dragPosition: CGPoint = .zero
    // 大きなサイズを維持
    private let radius: CGFloat = 80
    private let handleRadius: CGFloat = 40

    var body: some View {
        ZStack {
            // ジョイスティックの土台
            Circle()
                .stroke(Color.gray, lineWidth: 2)
                .frame(width: radius * 2, height: radius * 2)

            // ジョイスティックのハンドル
            Circle()
                .fill(Color.blue)
                .frame(width: handleRadius * 2, height: handleRadius * 2)
                .offset(x: dragPosition.x, y: dragPosition.y)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            let translation = value.translation
                            let distance = sqrt(pow(translation.width, 2) + pow(translation.height, 2))
                            
                            if distance < radius {
                                self.dragPosition = CGPoint(x: translation.width, y: translation.height)
                            } else {
                                let angle = atan2(translation.height, translation.width)
                                self.dragPosition = CGPoint(x: radius * cos(angle), y: radius * sin(angle))
                            }
                            
                            // Normalize position from -1 to 1
                            self.position = CGPoint(x: self.dragPosition.x / radius, y: self.dragPosition.y / radius)
                        }
                        .onEnded { _ in
                            self.dragPosition = .zero
                            self.position = .zero
                        }
                )
        }
    }
}
