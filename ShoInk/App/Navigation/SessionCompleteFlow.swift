import SwiftUI

/// Nội dung fullScreenCover cuối phiên: màn ăn mừng streak (nếu vừa giữ chuỗi) rồi Session complete.
struct SessionCompleteFlow: View {
    let container: AppContainer

    var body: some View {
        ZStack {
            if container.router.celebratesStreak {
                ScreenFactory.streakCelebration(container: container)
                    .transition(.opacity)
            } else {
                ScreenFactory.sessionComplete(container: container)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: container.router.celebratesStreak)
    }
}
