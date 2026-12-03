import SwiftUI

/// Trạng thái đang tải toàn màn/khối (thay cho `ProgressView().tint(...).frame(...)` lặp ở từng màn).
/// Giãn hết khung, căn giữa; nhãn tuỳ chọn bên dưới.
///
///     case .loading: ShoLoadingView()
///     ShoLoadingView("Translating…")             // JournalNew
///     ShoLoadingView(tone: .onBrand)             // trên nền Ai
struct ShoLoadingView: View {
    enum Tone: CaseIterable, Sendable {
        case standard, onBrand
    }

    private let label: LocalizedStringKey?
    private let tone: Tone

    init(_ label: LocalizedStringKey? = nil, tone: Tone = .standard) {
        self.label = label
        self.tone = tone
    }

    private var color: Color {
        tone == .onBrand ? Color.sho.textOnBrandSecondary : Color.sho.textSecondary
    }

    var body: some View {
        VStack(spacing: Spacing.sm) {
            ProgressView()
                .tint(color)
            if let label {
                Text(label)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(color)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(Spacing.screen)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: 0) {
        ShoLoadingView()
        ShoLoadingView("Translating…")
        ShoLoadingView(tone: .onBrand)
            .background(Color.sho.bgBrand)
    }
    .background(Color.sho.bgApp)
}
