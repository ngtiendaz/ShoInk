import SwiftUI

/// Learn › lộ trình (`design/screens/LearnPath.html`): một nút bài trên đường chấm + nhãn tên bài bên dưới.
/// Cùng ngôn ngữ với cảnh 2 của onboarding (`OnboardingPathScene.lessonNode`):
/// - bài thường: tròn 56 — xong = Ai + huy hiệu ✓ Kin; **bài kế** = Shu 66 có quầng Shu tint; khoá = Track, chữ Muted.
/// - `ringRadius`: bán kính vòng ngoài cùng (kể cả quầng) — để đường chấm bắt đầu / kết thúc đúng mép nút.
/// - checkpoint 関 / bài kiểm tra chương 試: ô vuông bo `Radius.sm` / `Radius.md`, Paper viền Kin; khoá = Track +
///   huy hiệu ổ khoá nhỏ.
/// Nhãn trong suốt (đường chấm đi vòng bên hông nút nên không cắt chữ). Không đổ bóng — chỉ màu phẳng như design.
/// Chạm → `action` (mở sheet bài).
struct LessonNode: View {
    let glyph: String
    let title: String
    let kind: Lesson.Kind
    let state: LessonState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: state == .current ? Spacing.sm : Spacing.xsPlus) {
                badge
                Text(verbatim: title)
                    .shoTextStyle(state == .current ? .uiCaptionBold : .uiCaption)
                    .foregroundStyle(state == .current ? Color.sho.textAccentDeep : Color.sho.textSecondary)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .buttonStyle(ShoPressableButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: title))
        .accessibilityValue(stateText)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: Nút

    private var size: CGFloat {
        (Self.ringRadius(kind: kind, state: state) - (state == .current ? Metrics.halo : 0)) * 2
    }

    private var shape: AnyShape {
        switch kind {
        case .lesson: AnyShape(Circle())
        case .checkpoint: AnyShape(RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
        case .chapterTest: AnyShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        }
    }

    private var fill: Color {
        switch (kind, state) {
        case (_, .locked): Color.sho.bgTrack
        case (.lesson, .done): Color.sho.bgBrand
        case (_, .current): kind == .lesson ? Color.sho.bgAccent : Color.sho.bgSurface
        default: Color.sho.bgSurface
        }
    }

    private var glyphColor: Color {
        switch (kind, state) {
        case (_, .locked): Color.sho.textMuted
        case (.lesson, .done): Color.sho.textOnBrand
        case (.lesson, .current): Color.sho.textOnAccent
        default: Color.sho.textGold
        }
    }

    private var border: Color? {
        switch (kind, state) {
        case (_, .locked): Color.sho.borderSubtle
        case (.lesson, _): nil
        default: Color.sho.borderGold
        }
    }

    private var badge: some View {
        Text(verbatim: glyph)
            .shoTextStyle(state == .current ? .jpPhrase : .jpTitle)
            .foregroundStyle(glyphColor)
            .frame(width: size, height: size)
            .background {
                if state == .current {
                    shape
                        .fill(kind == .lesson ? Color.sho.bgAccentTint : Color.sho.bgSunTint)
                        .frame(width: size + Metrics.halo * 2, height: size + Metrics.halo * 2)
                }
                shape.fill(fill)
            }
            .overlay {
                if let border {
                    // `AnyShape` không có `strokeBorder` → vẽ nét giữa rồi lùi vào nửa nét (giống strokeBorder).
                    shape
                        .stroke(border, lineWidth: ShoBorder.emphasis)
                        .padding(ShoBorder.emphasis / 2)
                }
            }
            .overlay(alignment: .bottomTrailing) { cornerBadge }
    }

    @ViewBuilder
    private var cornerBadge: some View {
        switch (kind, state) {
        case (_, .done):
            ShoIconView(.check, size: Metrics.cornerIcon)
                .foregroundStyle(Color.sho.textOnAccent)
                .frame(width: Metrics.corner, height: Metrics.corner)
                .background(Circle().fill(Color.sho.bgGold))
                .offset(x: Metrics.cornerOffset, y: Metrics.cornerOffset)
        case (.checkpoint, .locked), (.chapterTest, .locked):
            ShoIconView(.lock, size: Metrics.cornerIcon)
                .foregroundStyle(Color.sho.textMuted)
                .frame(width: Metrics.corner, height: Metrics.corner)
                .background(Circle().fill(Color.sho.bgSurface))
                .overlay(Circle().strokeBorder(Color.sho.borderDefault, lineWidth: ShoBorder.hairline))
                .offset(x: Metrics.cornerOffset, y: Metrics.cornerOffset)
        default:
            EmptyView()
        }
    }

    private var stateText: Text {
        switch state {
        case .done: Text("Done", comment: "Learn path lesson state for VoiceOver")
        case .current: Text("Up next", comment: "Learn path lesson state for VoiceOver")
        case .locked: Text("Locked", comment: "Learn path lesson state for VoiceOver")
        }
    }

    /// Bán kính vòng ngoài cùng của nút (kể cả quầng bài kế).
    static func ringRadius(kind: Lesson.Kind, state: LessonState) -> CGFloat {
        let size: CGFloat =
            switch (kind, state) {
            case (_, .current): Metrics.currentSize
            case (.chapterTest, _): Metrics.testSize
            default: Metrics.size
            }
        return size / 2 + (state == .current ? Metrics.halo : 0)
    }

    enum Metrics {
        static let size: CGFloat = 56
        static let currentSize: CGFloat = 66
        static let testSize: CGFloat = 62
        static let halo: CGFloat = 9
        static let corner: CGFloat = 22
        static let cornerIcon: CGFloat = 11
        static let cornerOffset: CGFloat = 4
    }
}

#Preview {
    HStack(spacing: Spacing.xl) {
        LessonNode(glyph: "一", title: "Greetings", kind: .lesson, state: .done) {}
        LessonNode(glyph: "四", title: "Time & days", kind: .lesson, state: .current) {}
        LessonNode(glyph: "五", title: "Shopping", kind: .lesson, state: .locked) {}
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}

#Preview("Checkpoint · test") {
    HStack(spacing: Spacing.xl) {
        LessonNode(glyph: "関", title: "Checkpoint", kind: .checkpoint, state: .done) {}
        LessonNode(glyph: "関", title: "Checkpoint", kind: .checkpoint, state: .current) {}
        LessonNode(glyph: "試", title: "Chapter test", kind: .chapterTest, state: .locked) {}
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
