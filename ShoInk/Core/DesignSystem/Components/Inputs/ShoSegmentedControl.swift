import SwiftUI

/// Segmented control (Figma: Segmented Control) — track `bgTrack`, padding 3, segment cao 30.
/// - Style `.surface`: thumb Paper + shadow segment-thumb, chữ Sumi bold (Write: Trace/Guided/Free).
/// - Style `.brand`: thumb Ai, chữ Washi bold (Me: JLPT level, Gentle/Standard/Strict).
/// - Layout `.hug`: ôm nội dung, chữ 12 (Write) · `.fill`: chia đều bề ngang, chữ 13 (Me).
struct ShoSegmentedControl<Value: Hashable>: View {
    enum Style: CaseIterable, Sendable {
        case surface
        case brand
    }

    enum Layout: CaseIterable, Sendable {
        case hug
        case fill
    }

    @Binding var selection: Value
    var segments: [ShoSegment<Value>]
    var style: Style
    var layout: Layout
    var label: LocalizedStringKey

    @Namespace private var thumbNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        _ label: LocalizedStringKey,
        selection: Binding<Value>,
        segments: [ShoSegment<Value>],
        style: Style = .surface,
        layout: Layout = .hug
    ) {
        self.label = label
        _selection = selection
        self.segments = segments
        self.style = style
        self.layout = layout
    }

    private var textStyle: ShoTextStyle { layout == .hug ? .uiCaption : .uiCallout }

    private var trackRadius: CGFloat { (Metrics.segmentHeight + Metrics.trackPadding * 2) / 2 }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(segments) { segment in
                segmentButton(segment)
            }
        }
        .padding(Metrics.trackPadding)
        .background(Color.sho.bgTrack, in: RoundedRectangle(cornerRadius: trackRadius, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(label))
    }

    private func segmentButton(_ segment: ShoSegment<Value>) -> some View {
        let isSelected = segment.value == selection
        return Button {
            guard !isSelected else { return }
            withAnimation(reduceMotion ? nil : .snappy(duration: Metrics.animationDuration)) {
                selection = segment.value
            }
        } label: {
            segment.title
                .shoTextStyle(textStyle)
                .fontWeight(isSelected ? .bold : .regular)
                .foregroundStyle(isSelected ? selectedTextColor : Color.sho.textSoft)
                .lineLimit(1)
                .padding(.horizontal, Spacing.sm)
                .frame(maxWidth: layout == .fill ? .infinity : nil)
                .frame(minHeight: Metrics.segmentHeight)
                .background {
                    if isSelected {
                        thumb.matchedGeometryEffect(id: "thumb", in: thumbNamespace)
                    }
                }
                // Hình cao 30 (track 36) nhưng vùng chạm ≥ 44: nới contentShape ra ngoài, không đổi layout.
                .padding(.vertical, Metrics.hitSlop)
                .contentShape(Rectangle())
                .padding(.vertical, -Metrics.hitSlop)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: isSelected) { _, new in new }
    }

    @ViewBuilder
    private var thumb: some View {
        let shape = Capsule()
        switch style {
        case .surface:
            shape.fill(Color.sho.bgSurface).shoShadow(.segmentThumb)
        case .brand:
            shape.fill(Color.sho.bgBrand)
        }
    }

    private var selectedTextColor: Color {
        switch style {
        case .surface: Color.sho.textPrimary
        case .brand: Color.sho.textOnBrand
        }
    }
}

private enum Metrics {
    /// Figma: segment cao 30, track padding 3.
    static let segmentHeight: CGFloat = 30
    static let trackPadding: CGFloat = 3
    static let animationDuration: Double = 0.25
    /// Nới vùng chạm mỗi phía (dọc) để đạt `ShoSize.touchMin`.
    static let hitSlop: CGFloat = max(0, (ShoSize.touchMin - segmentHeight) / 2)
}

private enum PreviewMode: Hashable { case trace, guided, free }
private enum PreviewStrictness: Hashable { case gentle, standard, strict }

#Preview {
    @Previewable @State var mode = PreviewMode.trace
    @Previewable @State var strictness = PreviewStrictness.standard
    @Previewable @State var level = "N4"

    VStack(alignment: .leading, spacing: Spacing.xxl) {
        ShoSegmentedControl("Practice mode", selection: $mode, segments: [
            ShoSegment(.trace, title: "Trace"),
            ShoSegment(.guided, title: "Guided"),
            ShoSegment(.free, title: "Free"),
        ])
        ShoSegmentedControl("Practice mode", selection: $mode, segments: [
            ShoSegment(.trace, title: "Trace"),
            ShoSegment(.guided, title: "Guided"),
            ShoSegment(.free, title: "Free"),
        ], style: .brand)
        ShoSegmentedControl("Stroke checking", selection: $strictness, segments: [
            ShoSegment(.gentle, title: "Gentle"),
            ShoSegment(.standard, title: "Standard"),
            ShoSegment(.strict, title: "Strict"),
        ], style: .brand, layout: .fill)
        ShoSegmentedControl("JLPT level", selection: $level,
                            segments: ["N5", "N4", "N3", "N2", "N1"].map { ShoSegment($0, verbatim: $0) },
                            style: .brand, layout: .fill)
        ShoSegmentedControl("Stroke checking", selection: $strictness, segments: [
            ShoSegment(.gentle, title: "Gentle"),
            ShoSegment(.standard, title: "Standard"),
            ShoSegment(.strict, title: "Strict"),
        ], layout: .fill)
    }
    .padding(Spacing.screen)
    .shoScreenBackground()
}
