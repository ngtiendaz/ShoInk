import SwiftUI

/// Một đoạn chữ Nhật, có hoặc không có cách đọc (furigana).
nonisolated struct FuriganaSegment: Sendable, Hashable {
    let text: String
    /// Cách đọc (kana) hiện phía trên; `nil`/rỗng = không có furigana.
    let reading: String?

    init(_ text: String, reading: String? = nil) {
        self.text = text
        self.reading = reading
    }

    var hasReading: Bool { !(reading ?? "").isEmpty }
}

/// FuriganaText — chữ Nhật có ruby: cách đọc căn giữa phía trên đoạn kanji, tự xuống dòng.
///
/// - Đoạn có furigana không bị cắt khi xuống dòng; chữ thường xuống dòng được ở mọi ký tự.
/// - Dấu đóng (、。」…) không đứng đầu dòng; dấu mở (「（…) không đứng cuối dòng.
/// - Mọi ô đều chừa chỗ furigana để các dòng cao bằng nhau (れ trong 木漏れ日).
///
/// ```swift
/// // Word hero
/// FuriganaText([.init("木", reading: "こ"), .init("漏", reading: "も"), .init("れ"), .init("日", reading: "び")],
///              baseStyle: .kanjiHero, readingStyle: .kanaReading, alignment: .center)
/// // Journal entry (trên nền Ai)
/// FuriganaText(segments, baseColor: .sho.textOnBrand, readingColor: .sho.textGold)
/// ```
struct FuriganaText: View {
    let segments: [FuriganaSegment]
    let baseStyle: ShoTextStyle
    let readingStyle: ShoTextStyle
    let baseColor: Color
    let readingColor: Color
    let characterSpacing: CGFloat
    let lineSpacing: CGFloat
    let alignment: HorizontalAlignment

    /// - Parameters:
    ///   - baseStyle: style chữ chính (mặc định JP/Sentence — Shippori Mincho).
    ///   - readingStyle: style furigana (mặc định UI/Furigana; Word hero dùng `.kanaReading`).
    ///   - characterSpacing: khoảng cách giữa các ô chữ (hero: `Spacing.xxs / 2`).
    ///   - lineSpacing: khoảng cách giữa các dòng.
    ///   - alignment: căn dòng `.leading` / `.center` / `.trailing`.
    init(
        _ segments: [FuriganaSegment],
        baseStyle: ShoTextStyle = .jpSentence,
        readingStyle: ShoTextStyle = .uiFurigana,
        baseColor: Color = Color.sho.textPrimary,
        readingColor: Color = Color.sho.textSecondary,
        characterSpacing: CGFloat = 0,
        lineSpacing: CGFloat = Spacing.xxs,
        alignment: HorizontalAlignment = .leading
    ) {
        self.segments = segments
        self.baseStyle = baseStyle
        self.readingStyle = readingStyle
        self.baseColor = baseColor
        self.readingColor = readingColor
        self.characterSpacing = characterSpacing
        self.lineSpacing = lineSpacing
        self.alignment = alignment
    }

    var body: some View {
        FuriganaFlowLayout(spacing: characterSpacing, lineSpacing: lineSpacing, alignment: alignment) {
            ForEach(Array(Self.units(from: segments).enumerated()), id: \.offset) { _, unit in
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(Array(unit.enumerated()), id: \.offset) { _, segment in
                        cell(segment)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: segments.map(\.text).joined()))
    }

    private func cell(_ segment: FuriganaSegment) -> some View {
        VStack(spacing: 0) {
            Text(verbatim: segment.hasReading ? (segment.reading ?? "") : " ")
                .shoTextStyle(readingStyle)
                .foregroundStyle(readingColor)
                .opacity(segment.hasReading ? 1 : 0)
                .lineLimit(1)
                .fixedSize()
            Text(verbatim: segment.text)
                .shoTextStyle(baseStyle)
                .foregroundStyle(baseColor)
                .lineLimit(1)
                .fixedSize()
        }
    }

    // MARK: Units (đơn vị không được cắt khi xuống dòng)

    /// Dấu không được đứng đầu dòng (gắn vào ô trước).
    private static let closingPunctuation: Set<Character> = [
        "、", "。", "，", "．", "・", "：", "；", "！", "？", "!", "?", ",", ".",
        "」", "』", "）", "】", "〉", "》", ")", "ー", "…", "〜",
        "ぁ", "ぃ", "ぅ", "ぇ", "ぉ", "っ", "ゃ", "ゅ", "ょ", "ゎ",
        "ァ", "ィ", "ゥ", "ェ", "ォ", "ッ", "ャ", "ュ", "ョ", "ヮ",
    ]
    /// Dấu không được đứng cuối dòng (gắn vào ô sau).
    private static let openingPunctuation: Set<Character> = ["「", "『", "（", "【", "〈", "《", "("]

    static func units(from segments: [FuriganaSegment]) -> [[FuriganaSegment]] {
        var units: [[FuriganaSegment]] = []
        var pendingPrefix: [FuriganaSegment] = []

        func append(_ segment: FuriganaSegment, isClosing: Bool) {
            if isClosing, pendingPrefix.isEmpty, !units.isEmpty {
                units[units.count - 1].append(segment)
            } else {
                units.append(pendingPrefix + [segment])
                pendingPrefix = []
            }
        }

        for segment in segments where !segment.text.isEmpty {
            if segment.hasReading {
                append(segment, isClosing: false)
                continue
            }
            for character in segment.text {
                let piece = FuriganaSegment(String(character))
                if openingPunctuation.contains(character) {
                    pendingPrefix.append(piece)
                } else {
                    append(piece, isClosing: closingPunctuation.contains(character))
                }
            }
        }
        if !pendingPrefix.isEmpty { units.append(pendingPrefix) }
        return units
    }
}

/// Flow layout: xếp các ô theo hàng, hết chỗ thì xuống dòng; căn đáy trong mỗi hàng.
private struct FuriganaFlowLayout: Layout {
    let spacing: CGFloat
    let lineSpacing: CGFloat
    let alignment: HorizontalAlignment

    private struct Line {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func lines(for sizes: [CGSize], maxWidth: CGFloat) -> [Line] {
        var lines: [Line] = []
        var line = Line()
        for (index, size) in sizes.enumerated() {
            let added = line.indices.isEmpty ? size.width : line.width + spacing + size.width
            if !line.indices.isEmpty, added > maxWidth {
                lines.append(line)
                line = Line()
            }
            line.width = line.indices.isEmpty ? size.width : line.width + spacing + size.width
            line.height = max(line.height, size.height)
            line.indices.append(index)
        }
        if !line.indices.isEmpty { lines.append(line) }
        return lines
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let lines = lines(for: sizes, maxWidth: proposal.width ?? .infinity)
        let width = lines.map(\.width).max() ?? 0
        let height = lines.map(\.height).reduce(0, +) + lineSpacing * CGFloat(max(lines.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        var y = bounds.minY
        for line in lines(for: sizes, maxWidth: bounds.width) {
            var x: CGFloat
            switch alignment {
            case .center: x = bounds.minX + (bounds.width - line.width) / 2
            case .trailing: x = bounds.maxX - line.width
            default: x = bounds.minX
            }
            for index in line.indices {
                let size = sizes[index]
                subviews[index].place(
                    at: CGPoint(x: x, y: y + line.height - size.height),
                    proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += line.height + lineSpacing
        }
    }
}

#Preview {
    let hero: [FuriganaSegment] = [
        .init("木", reading: "こ"), .init("漏", reading: "も"), .init("れ"), .init("日", reading: "び"),
    ]
    let sentence: [FuriganaSegment] = [
        .init("今朝", reading: "けさ"), .init("、"), .init("駅", reading: "えき"), .init("まで"),
        .init("歩", reading: "ある"), .init("きました。"), .init("葉", reading: "は"), .init("が"),
        .init("赤", reading: "あか"), .init("くなっていて、"), .init("空気", reading: "くうき"), .init("が"),
        .init("冷", reading: "つめ"), .init("たかったです。"),
    ]
    ScrollView {
        VStack(alignment: .leading, spacing: Spacing.xxl) {
            FuriganaText(hero, baseStyle: .kanjiHero, readingStyle: .kanaReading,
                         characterSpacing: Spacing.xxs / 2, alignment: .center)
                .frame(maxWidth: .infinity)
            FuriganaText(sentence)
                .padding(Spacing.card)
                .background(Color.sho.bgSurface, in: RoundedRectangle(cornerRadius: Radius.lg))
            FuriganaText(sentence, baseColor: Color.sho.textOnBrand, readingColor: Color.sho.textGold)
                .padding(Spacing.card)
                .background(Color.sho.bgBrand, in: RoundedRectangle(cornerRadius: Radius.xl))
        }
        .padding(Spacing.screen)
    }
    .background(Color.sho.bgApp)
}
