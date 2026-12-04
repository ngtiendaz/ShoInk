import SwiftUI

/// Cảnh 2 · Phiên 15 phút — 3 cột New word → Write → Copy: ô sáng lên kèm dấu tích, thanh tiến độ ngay dưới
/// **cùng cột** chạy đầy (ô và thanh chung một cột nên luôn thẳng hàng), đủ 3 bước thì con dấu 完 đóng xuống.
/// Lặp lại khi màn đang hiện. Reduce Motion: hiện trạng thái đã xong.
struct OnboardingSessionScene: View {
    let isActive: Bool

    /// Số bước đã xong (0…3).
    @State private var doneCount = 0
    @State private var showsSeal = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Tile {
        let glyph: String
        let title: LocalizedStringKey
    }

    private static let tiles = [
        Tile(glyph: "木", title: "New word"),
        Tile(glyph: "書", title: "Write"),
        Tile(glyph: "七転", title: "Copy"),
    ]

    var body: some View {
        VStack(spacing: Spacing.xl) {
            HStack(alignment: .top, spacing: Spacing.sm) {
                ForEach(Array(Self.tiles.enumerated()), id: \.offset) { index, tile in
                    column(tile, isDone: index < doneCount, isCurrent: index == doneCount)
                }
            }
            // Chỗ cố định cho con dấu để cảnh không nhảy khi dấu hiện ra.
            ZStack {
                if showsSeal {
                    HankoSeal("完", variant: .shu, size: .large, animatesIn: true)
                }
            }
            .frame(height: Metrics.sealSlot)
        }
        .frame(width: Metrics.width)
        .task(id: isActive) { await play() }
    }

    /// Một cột: ô (chữ + nhãn, tích góc phải trên) và thanh tiến độ ngay dưới, cùng bề rộng.
    private func column(_ tile: Tile, isDone: Bool, isCurrent: Bool) -> some View {
        VStack(spacing: Spacing.sm) {
            VStack(spacing: Spacing.xs) {
                Text(verbatim: tile.glyph)
                    .shoTextStyle(.jpTitle)
                    .foregroundStyle(isDone || isCurrent ? Color.sho.textPrimary : Color.sho.textMuted)
                    .lineLimit(1)
                Text(tile.title)
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(isDone ? Color.sho.textBrand : Color.sho.textSecondary)
            }
            .frame(maxWidth: .infinity, minHeight: Metrics.tileHeight)
            .background(RoundedRectangle(cornerRadius: Radius.md).fill(Color.sho.bgSurface))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.md)
                    .strokeBorder(
                        isDone ? Color.sho.borderBrand : Color.sho.borderDefault,
                        lineWidth: isDone ? Metrics.doneBorder : Metrics.border)
            }
            .overlay(alignment: .topTrailing) {
                if isDone {
                    ShoIconView(.check, size: Metrics.checkSize)
                        .foregroundStyle(Color.sho.iconOnBrand)
                        .background(Circle().fill(Color.sho.bgBrand))
                        .offset(x: Metrics.checkOffset, y: -Metrics.checkOffset)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .scaleEffect(isCurrent && !reduceMotion ? Metrics.currentScale : 1)
            Capsule()
                .fill(Color.sho.bgTrack)
                .frame(height: Metrics.barHeight)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(isDone ? Color.sho.bgBrand : Color.sho.textGold)
                        .frame(maxWidth: isDone ? .infinity : isCurrent ? Metrics.currentBarWidth : 0)
                }
        }
    }

    private func play() async {
        guard isActive else {
            doneCount = 0
            showsSeal = false
            return
        }
        guard !reduceMotion else {
            doneCount = Self.tiles.count
            showsSeal = true
            return
        }
        while !Task.isCancelled {
            doneCount = 0
            showsSeal = false
            guard await OnboardingTiming.wait(Metrics.stepInterval) else { return }
            for step in 1...Self.tiles.count {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) { doneCount = step }
                guard await OnboardingTiming.wait(Metrics.stepInterval) else { return }
            }
            showsSeal = true
            guard await OnboardingTiming.wait(Metrics.hold) else { return }
            withAnimation(.easeInOut(duration: Metrics.resetDuration)) {
                doneCount = 0
                showsSeal = false
            }
            guard await OnboardingTiming.wait(Metrics.resetDuration) else { return }
        }
    }

    private enum Metrics {
        static let width: CGFloat = 280
        static let tileHeight: CGFloat = 96
        static let border: CGFloat = 1
        static let doneBorder: CGFloat = 1.5
        static let checkSize: CGFloat = 20
        static let checkOffset: CGFloat = 7
        static let currentScale: CGFloat = 1.04
        static let barHeight: CGFloat = 4
        static let currentBarWidth: CGFloat = 14
        /// Chỗ cho con dấu 完 `.large` (112).
        static let sealSlot: CGFloat = 112
        static let stepInterval: Double = 0.8
        static let hold: Double = 2.2
        static let resetDuration: Double = 0.35
    }
}

#Preview {
    OnboardingStage { OnboardingSessionScene(isActive: true) }
        .shoScreenBackground()
}
