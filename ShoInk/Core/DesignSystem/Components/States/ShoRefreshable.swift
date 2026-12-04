import SwiftUI

/// Kéo để tải lại với vòng ensō (thay `.refreshable` hệ thống — MOTION_PLAN §4.2, 2026-12-04):
/// kéo xuống thì nét ensō vẽ dần theo quãng kéo; đủ ngưỡng (72 pt) → rung nhẹ; thả tay → nội dung dừng
/// cách đỉnh 56 pt, `InkLoader` quay tới khi `action` xong (tối thiểu 0,6 s) rồi nội dung trượt về.
/// Đặt trực tiếp trên `ScrollView` gốc của màn. VoiceOver: thao tác "Refresh".
///
///     ScrollView { … }
///         .shoRefreshable { await viewModel.load() }
///         .shoRefreshable(tone: .onBrand) { … }   // đỉnh màn là nền Ai (Today)
extension View {
    func shoRefreshable(
        tone: InkLoader.Tone = .standard,
        action: @escaping @MainActor () async -> Void
    ) -> some View {
        modifier(ShoRefreshModifier(tone: tone, action: action))
    }
}

private struct ShoRefreshModifier: ViewModifier {
    let tone: InkLoader.Tone
    let action: @MainActor () async -> Void

    /// Quãng kéo quá đỉnh (pt), 0 khi không kéo.
    @State private var pull: CGFloat = 0
    @State private var isInteracting = false
    @State private var isArmed = false
    @State private var isRefreshing = false

    func body(content: Content) -> some View {
        content
            .contentMargins(.top, isRefreshing ? Metrics.refreshingInset : 0, for: .scrollContent)
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                -(geometry.contentOffset.y + geometry.contentInsets.top)
            } action: { _, value in
                pull = max(value, 0)
                if isInteracting, !isRefreshing {
                    isArmed = pull >= Metrics.threshold
                }
            }
            .onScrollPhaseChange { _, phase in
                let wasInteracting = isInteracting
                isInteracting = phase == .interacting
                if wasInteracting, !isInteracting, isArmed {
                    refresh()
                }
            }
            .overlay(alignment: .top) { indicator }
            .sensoryFeedback(.impact(weight: .light), trigger: isArmed) { _, armed in armed }
            .accessibilityAction(named: Text("Refresh")) { refresh() }
    }

    /// Nằm giữa khoảng trống phía trên nội dung (mép trên safe area → đỉnh nội dung).
    private var indicator: some View {
        let gap = pull + (isRefreshing ? Metrics.refreshingInset : 0)
        let progress = min(pull / Metrics.threshold, 1)
        return Group {
            if isRefreshing {
                InkLoader(diameter: Metrics.indicatorSize, tone: tone)
            } else {
                EnsoStroke(
                    progress: progress * EnsoStroke.maxTrim, diameter: Metrics.indicatorSize, color: tone.color)
                    .opacity(min(progress * Metrics.fadeInRate, 1))
            }
        }
        .frame(width: Metrics.indicatorSize, height: Metrics.indicatorSize)
        .offset(y: (gap - Metrics.indicatorSize) / 2)
        .opacity(gap > Metrics.minVisibleGap ? 1 : 0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func refresh() {
        guard !isRefreshing else { return }
        isArmed = false
        withAnimation(.snappy(duration: Metrics.settleDuration)) { isRefreshing = true }
        Task {
            let clock = ContinuousClock()
            let start = clock.now
            await action()
            let elapsed = clock.now - start
            if elapsed < Metrics.minimumDuration {
                try? await Task.sleep(for: Metrics.minimumDuration - elapsed)
            }
            withAnimation(.snappy(duration: Metrics.settleDuration)) { isRefreshing = false }
        }
    }
}

private enum Metrics {
    static let threshold: CGFloat = 72
    static let refreshingInset: CGFloat = 56
    static let indicatorSize: CGFloat = 28
    static let minVisibleGap: CGFloat = 4
    /// Hiện rõ hẳn khi kéo được 2/3 ngưỡng.
    static let fadeInRate: CGFloat = 1.5
    static let settleDuration: Double = 0.3
    /// Phase 1 dữ liệu giả trả về ngay — giữ vòng quay đủ lâu để người dùng thấy đã tải lại.
    static let minimumDuration: Duration = .milliseconds(600)
}

#Preview {
    ScrollView {
        VStack(spacing: Spacing.sm) {
            ForEach(0..<12, id: \.self) { index in
                ShoCard(elevation: .flat, padding: Spacing.md) {
                    Text(verbatim: "Row \(index)").frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(Spacing.screen)
    }
    .shoRefreshable { try? await Task.sleep(for: .seconds(1)) }
    .shoScreenBackground()
}
