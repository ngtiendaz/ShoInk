import SwiftUI

/// Khung sân khấu của cảnh onboarding: cảnh dựng ở kích thước thiết kế cố định (300 × 300) rồi thu nhỏ
/// cho vừa chỗ còn lại (máy nhỏ / màn cuối có thêm chọn cấp), không bao giờ phóng to.
struct OnboardingStage<Content: View>: View {
    static var designSize: CGSize { CGSize(width: 300, height: 300) }

    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { geometry in
            let size = Self.designSize
            let scale = min(1, geometry.size.width / size.width, geometry.size.height / size.height)
            content
                .frame(width: size.width, height: size.height)
                .scaleEffect(scale)
                .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .accessibilityHidden(true)
    }
}

/// Nhịp chung của các cảnh.
enum OnboardingTiming {
    /// Chờ `seconds`; trả `false` khi task bị huỷ (rời màn) để cảnh dừng ngay.
    static func wait(_ seconds: Double) async -> Bool {
        (try? await Task.sleep(for: .seconds(seconds))) != nil
    }
}
