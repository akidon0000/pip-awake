import SwiftUI

/// 映像の角丸。細いバーで両端が半円につぶれないように、高さに合わせて丸みを小さくする
struct FrameShape: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = min(12, rect.height * 0.2)
        return Path(roundedRect: rect, cornerRadius: radius, style: .continuous)
    }
}
