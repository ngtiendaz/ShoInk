import SwiftUI

/// Notebook › bìa sổ tay kiểu D (`design/screens/NotebookShelf.html`, chốt 2026-12-10): sổ da bìa cứng —
/// vân da (texture `leather-grain` nhân màu), chỉ may viền, dây chun dọc sát mép phải, mép giấy lộ bên phải,
/// đai giấy ngang phía dưới: 4 vạch màu + tên sổ (trên) + tên Nhật (dưới, chỉ khi có), dài thì "…".
/// Tên + số từ đầy đủ nằm dưới bìa: `NotebookShelfItem`. `scale` phóng cả bìa (lưới My notebooks 1.3, sheet tạo sổ).
/// (Bỏ logo 書 tròn trên bìa — 2026-12-10.)
struct LeatherNotebookCover: View {
    let name: String
    let japaneseName: String?
    let cover: UserNotebook.Cover
    var scale: CGFloat = 1

    /// Cỡ bìa gốc (scale 1) (chữ nhật dọc hơi vuông ~4:5) — ô "New notebook" dùng chung.
    static let size = CGSize(width: Metrics.width, height: Metrics.height)

    var body: some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: Metrics.spineRadius, bottomLeadingRadius: Metrics.spineRadius,
            bottomTrailingRadius: Metrics.edgeRadius, topTrailingRadius: Metrics.edgeRadius, style: .continuous)
        ZStack(alignment: .bottomLeading) {
            leather
            sleeve
                .padding(.bottom, Metrics.sleeveBottom)
            strap
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, Metrics.strapTrailing)
        }
        .frame(width: Metrics.width, height: Metrics.height)
        .clipShape(shape)
        .background(alignment: .trailing) { pageEdge }
        .shoShadow(.floating)
        .scaleEffect(scale, anchor: .topLeading)
        .frame(width: Metrics.width * scale, height: Metrics.height * scale, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    // MARK: Lớp da

    private var leather: some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: Metrics.spineRadius, bottomLeadingRadius: Metrics.spineRadius,
            bottomTrailingRadius: Metrics.edgeRadius, topTrailingRadius: Metrics.edgeRadius, style: .continuous)
        return ZStack {
            cover.leather
            Image(Metrics.grainAsset)
                .resizable(resizingMode: .tile)
                .blendMode(.multiply)
            // Ánh sáng góc trên trái, tối dần góc dưới phải.
            RadialGradient(
                colors: [Color.sho.onLeather.opacity(0.16), .clear], center: .topLeading, startRadius: 0,
                endRadius: Metrics.height)
            RadialGradient(
                colors: [Color.sho.bgInverse.opacity(0.18), .clear], center: .bottomTrailing, startRadius: 0,
                endRadius: Metrics.height * 0.8)
            // Gáy hơi tối.
            LinearGradient(
                colors: [Color.sho.bgInverse.opacity(0.18), .clear], startPoint: .leading,
                endPoint: UnitPoint(x: 0.06, y: 0.5))
            RoundedRectangle(cornerRadius: Metrics.stitchRadius, style: .continuous)
                .strokeBorder(
                    Color.sho.onLeather.opacity(0.24),
                    style: StrokeStyle(lineWidth: ShoBorder.hairline, dash: Metrics.stitchDash))
                .padding(Metrics.stitchInset)
        }
        .compositingGroup()
        .clipShape(shape)
    }

    private var pageEdge: some View {
        UnevenRoundedRectangle(
            bottomTrailingRadius: Metrics.pageRadius, topTrailingRadius: Metrics.pageRadius, style: .continuous)
            .fill(Color.sho.bgSurface)
            .overlay {
                UnevenRoundedRectangle(
                    bottomTrailingRadius: Metrics.pageRadius, topTrailingRadius: Metrics.pageRadius,
                    style: .continuous)
                    .strokeBorder(Color.sho.borderDefault, lineWidth: ShoBorder.hairline)
            }
            .frame(width: Metrics.pageDepth * 2, height: Metrics.height - Metrics.pageInset * 2)
            .offset(x: Metrics.pageDepth)
    }

    // MARK: Đai giấy

    private var sleeve: some View {
        HStack(alignment: .top, spacing: Spacing.xsPlus) {
            HStack(spacing: Metrics.markGap) {
                ForEach(Array(markColors.enumerated()), id: \.offset) { _, color in
                    Rectangle()
                        .fill(color)
                        .frame(width: Metrics.markWidth, height: Metrics.markHeight)
                }
            }
            .padding(.top, Spacing.xxxs)
            VStack(alignment: .leading, spacing: Spacing.xxxs) {
                Text(verbatim: name)
                    .shoTextStyle(.uiCoverLabel)
                    .foregroundStyle(Color.sho.textPrimary)
                if let japaneseName, !japaneseName.isEmpty {
                    Text(verbatim: japaneseName)
                        .shoTextStyle(.jpCoverLabel)
                        .foregroundStyle(Color.sho.textSecondary)
                }
            }
            .lineLimit(1)
            .truncationMode(.tail)
            .padding(.trailing, Metrics.strapTrailing + Metrics.strapWidth + Spacing.xxs)
        }
        .padding(.leading, Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Metrics.sleeveHeight, alignment: .leading)
        .background(Color.sho.bgSurface.shadow(.drop(color: Color.sho.bgInverse.opacity(0.18), radius: 1, y: 1)))
    }

    private var markColors: [Color] {
        [cover.strap, Color.sho.bgAccent, cover.leather, Color.sho.bgBrand]
    }

    private var strap: some View {
        Rectangle()
            .fill(cover.strap)
            .overlay(alignment: .leading) {
                Rectangle().fill(Color.sho.onLeather.opacity(0.2)).frame(width: ShoBorder.hairline)
            }
            .overlay(alignment: .trailing) {
                Rectangle().fill(Color.sho.bgInverse.opacity(0.25)).frame(width: ShoBorder.hairline)
            }
            .frame(width: Metrics.strapWidth)
            .shadow(color: Color.sho.bgInverse.opacity(0.25), radius: 1, x: 1)
    }

    private enum Metrics {
        static let width: CGFloat = 124
        static let height: CGFloat = 156
        static let spineRadius: CGFloat = 6
        static let edgeRadius: CGFloat = 9
        static let grainAsset = "leather-grain"
        static let stitchInset: CGFloat = 5
        static let stitchRadius: CGFloat = 4
        static let stitchDash: [CGFloat] = [3, 2]
        static let pageDepth: CGFloat = 3
        static let pageInset: CGFloat = 5
        static let pageRadius: CGFloat = 3
        static let sleeveBottom: CGFloat = 22
        static let markGap: CGFloat = 2
        static let markWidth: CGFloat = 3
        static let markHeight: CGFloat = 18
        /// Đai cao cố định → mọi bìa đều nhau dù có / không có tên Nhật.
        static let sleeveHeight: CGFloat = 40
        static let strapWidth: CGFloat = 7
        static let strapTrailing: CGFloat = 16
    }
}

/// Một cuốn trên kệ: bìa + dưới bìa tên sổ (UI/Body strong) và "48 words" (UI/Caption), rộng bằng bìa, dài thì "…".
struct NotebookShelfItem: View {
    let name: String
    let japaneseName: String?
    let wordCount: Int
    let cover: UserNotebook.Cover
    var scale: CGFloat = 1

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            LeatherNotebookCover(name: name, japaneseName: japaneseName, cover: cover, scale: scale)
            VStack(alignment: .leading, spacing: Spacing.xxxs) {
                Text(verbatim: name)
                    .shoTextStyle(.uiBodyStrong)
                    .foregroundStyle(Color.sho.textPrimary)
                Text("\(wordCount) words")
                    .shoTextStyle(.uiCaption)
                    .foregroundStyle(Color.sho.textSecondary)
            }
            .lineLimit(1)
            .truncationMode(.tail)
            .padding(.leading, Spacing.xxxs)
        }
        .frame(width: LeatherNotebookCover.size.width * scale, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(name) notebook, \(wordCount) words"))
    }
}

/// Ô "+ New notebook" cuối kệ: cùng cỡ bìa, viền gạch.
struct NewNotebookTile: View {
    var body: some View {
        VStack(spacing: Spacing.xsPlus) {
            ShoIconView(.add, size: ShoSize.iconMedium)
                .foregroundStyle(Color.sho.textBrand)
                .frame(width: ShoSize.buttonSmall, height: ShoSize.buttonSmall)
                .background(Circle().fill(Color.sho.bgSurface))
                .overlay(Circle().strokeBorder(Color.sho.borderDefault, lineWidth: ShoBorder.hairline))
            Text("New notebook")
                .shoTextStyle(.uiCaption)
                .foregroundStyle(Color.sho.textSecondary)
        }
        .frame(width: LeatherNotebookCover.size.width, height: LeatherNotebookCover.size.height)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.xs, style: .continuous)
                .strokeBorder(Color.sho.borderStrong, style: StrokeStyle(lineWidth: ShoBorder.emphasis, dash: Self.dash)))
        .accessibilityElement(children: .combine)
    }

    private static let dash: [CGFloat] = [5, 4]
}

extension UserNotebook.Cover {
    /// Tên màu cho VoiceOver (ô chọn màu bìa).
    var title: LocalizedStringResource {
        switch self {
        case .indigo: LocalizedStringResource("Indigo", comment: "Notebook cover color")
        case .ochre: LocalizedStringResource("Ochre", comment: "Notebook cover color")
        case .moss: LocalizedStringResource("Moss", comment: "Notebook cover color")
        case .charcoal: LocalizedStringResource("Charcoal", comment: "Notebook cover color")
        }
    }

    var leather: Color {
        switch self {
        case .indigo: Color.sho.leatherIndigo
        case .ochre: Color.sho.leatherOchre
        case .moss: Color.sho.leatherMoss
        case .charcoal: Color.sho.leatherCharcoal
        }
    }

    var strap: Color {
        switch self {
        case .indigo: Color.sho.leatherIndigoStrap
        case .ochre: Color.sho.leatherOchreStrap
        case .moss: Color.sho.leatherMossStrap
        case .charcoal: Color.sho.leatherCharcoalStrap
        }
    }
}

#Preview {
    ScrollView(.horizontal) {
        HStack(alignment: .top, spacing: Spacing.md) {
            NotebookShelfItem(name: "JLPT N5", japaneseName: "日本語 N5", wordCount: 48, cover: .indigo)
            NotebookShelfItem(name: "Travel phrases for Kyoto", japaneseName: "京都旅行のフレーズ", wordCount: 21, cover: .ochre)
            NotebookShelfItem(name: "Anime lines", japaneseName: nil, wordCount: 12, cover: .moss)
            NotebookShelfItem(name: "Cooking", japaneseName: "料理", wordCount: 9, cover: .charcoal)
            NewNotebookTile()
        }
        .padding(Spacing.screen)
    }
    .shoScreenBackground()
}
