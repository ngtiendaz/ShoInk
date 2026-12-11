import SwiftUI

/// Trạng thái đang tải toàn màn/khối: vòng ensō `InkLoader` (từ 2026-12-04, thay `ProgressView`) + nhãn tuỳ chọn.
/// Giãn hết khung, căn giữa. Tải xong trong 300 ms thì không hiện gì (tránh nháy) — MOTION_PLAN §1.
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

    @State private var isVisible = false

    private var color: Color {
        tone == .onBrand ? Color.sho.textOnBrandSecondary : Color.sho.textSecondary
    }

    var body: some View {
        VStack(spacing: Spacing.md) {
            InkLoader(tone: tone == .onBrand ? .onBrand : .standard)
            if let label {
                Text(label)
                    .shoTextStyle(.uiCallout)
                    .foregroundStyle(color)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(Spacing.screen)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(isVisible ? 1 : 0)
        .task {
            try? await Task.sleep(for: Metrics.showDelay)
            withAnimation(.easeOut(duration: Metrics.fadeInDuration)) { isVisible = true }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label.map { Text($0) } ?? Text("Loading"))
    }
}

private enum Metrics {
    static let showDelay: Duration = .milliseconds(300)
    static let fadeInDuration: Double = 0.2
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
