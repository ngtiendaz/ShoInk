import SwiftUI

/// `Shape` của một nét mẫu KanjiVG, co giãn vào khung (aspect-fit). Dùng với `.trim(from:to:)` để animate.
///
/// ```swift
/// StrokeShape(StrokePath(d)).trim(from: 0, to: progress).stroke(Color.sho.textPrimary, style: style)
/// ```
struct StrokeShape: Shape {
    let stroke: StrokePath

    init(_ stroke: StrokePath) {
        self.stroke = stroke
    }

    init(_ d: String) {
        self.stroke = StrokePath(d)
    }

    nonisolated func path(in rect: CGRect) -> Path {
        stroke.path(in: rect)
    }
}

/// Kiểu nét bút mực chung: đầu tròn, góc tròn, độ dày theo cạnh ô.
extension StrokeStyle {
    static func shoInk(width: CGFloat) -> StrokeStyle {
        StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
    }
}

#Preview {
    let strokes = ["M16,38 L93,38", "M54,12 L54,98", "M53,40 C44,58 30,74 14,84", "M56,40 C66,58 80,72 95,82"]
    ZStack {
        ForEach(strokes, id: \.self) { d in
            StrokeShape(d).stroke(Color.sho.textPrimary, style: .shoInk(width: 8))
        }
    }
    .frame(width: 160, height: 160)
    .background(Color.sho.bgSurface)
    .padding()
    .background(Color.sho.bgApp)
}
