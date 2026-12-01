import SwiftUI

/// Phần cuối mặc định của `SettingsRow`: giá trị hiện tại (Stone) + chevron "›".
/// Dùng với `SettingsRow(_:value:action:)`.
struct SettingsRowValue: View {
    private let value: Text?
    private let showsChevron: Bool

    /// - Parameter value: `Text` để nhận cả chuỗi đã bản địa hoá ("15 min") lẫn chuỗi hệ thống (tên ngôn ngữ).
    init(_ value: Text?, showsChevron: Bool = true) {
        self.value = value
        self.showsChevron = showsChevron
    }

    var body: some View {
        HStack(spacing: Spacing.xxs) {
            if let value {
                value
                    .shoTextStyle(.uiBody)
                    .foregroundStyle(Color.sho.textSecondary)
                    .multilineTextAlignment(.trailing)
            }
            if showsChevron {
                ShoIconView(.forward, size: ShoSize.iconSmall)
                    .foregroundStyle(Color.sho.iconSecondary)
            }
        }
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        SettingsRowValue(Text(verbatim: "15 min"))
        SettingsRowValue(Text(verbatim: "English"))
        SettingsRowValue(nil)
    }
    .padding(Spacing.xxl)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
