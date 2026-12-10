import SwiftUI

/// Elevation (Figma: Foundations › Effect styles). Drop shadow, spread 0.
enum ShoShadow: CaseIterable {
    /// Thẻ.
    case raised
    /// Ô viết, flashcard.
    case floating
    /// Tab bar, tool pill.
    case tabBar
    case buttonPrimary
    case buttonAccent
    case buttonBrand
    case segmentThumb
    /// Linh vật Daruma trên nền sáng — bóng ấm Shu deep thay vì Ai.
    case mascot

    fileprivate var spec: (color: Color, opacity: Double, y: CGFloat, blur: CGFloat) {
        switch self {
        case .raised: (Color.sho.bgBrand, 0.07, 10, 28)
        case .floating: (Color.sho.bgBrand, 0.09, 14, 34)
        case .tabBar: (Color.sho.bgBrand, 0.08, 8, 24)
        case .buttonPrimary: (Color.sho.bgInverse, 0.18, 10, 24)
        case .buttonAccent: (Color.sho.bgAccent, 0.30, 10, 24)
        case .buttonBrand: (Color.sho.bgBrand, 0.22, 10, 22)
        case .segmentThumb: (Color.sho.bgInverse, 0.12, 1, 3)
        case .mascot: (Color.sho.textAccentDeep, 0.18, 10, 28)
        }
    }
}

extension View {
    /// `.shoShadow(.raised)` — blur Figma = 2 × radius SwiftUI.
    func shoShadow(_ shadow: ShoShadow) -> some View {
        let spec = shadow.spec
        return self.compositingGroup().shadow(color: spec.color.opacity(spec.opacity), radius: spec.blur / 2, x: 0, y: spec.y)
    }
}

/// Độ mờ dùng chung (hoạ tiết, trạng thái).
enum ShoOpacity {
    /// Hoạ tiết shippo.
    static let pattern: Double = 0.07
    static let disabled: Double = 0.4
    static let pressed: Double = 0.85
}

#Preview {
    VStack(spacing: 28) {
        ForEach(ShoShadow.allCases, id: \.self) { shadow in
            RoundedRectangle(cornerRadius: Radius.lg)
                .fill(Color.sho.bgSurface)
                .frame(height: 44)
                .shoShadow(shadow)
                .overlay(Text(verbatim: "\(shadow)").font(.sho.uiCaption))
        }
    }
    .padding(Spacing.xxl)
    .background(Color.sho.bgApp)
}
