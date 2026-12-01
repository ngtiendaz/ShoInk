import SwiftUI

/// Phần giữa của `TopBar`. Ba kiểu theo các màn:
/// - `TopBarTitle(overline:)` — nhãn in hoa nhỏ ("WORD OF THE DAY", "SUN, NOV 15").
/// - `TopBarTitle(_:subtitle:)` — tên màn đậm + dòng phụ ("New entry" / ngày).
/// - `TopBarTitle(japanese:english:)` — chữ Nhật Mincho + tên tiếng Anh ("復習 Review").
struct TopBarTitle: View {
    private enum Kind {
        case overline(Text)
        case title(LocalizedStringKey, subtitle: String?)
        case bilingual(japanese: String, english: LocalizedStringKey)
    }

    private let kind: Kind

    /// Nhãn UI in hoa (UI/Overline).
    init(overline: LocalizedStringKey) {
        kind = .overline(Text(overline))
    }

    /// Nhãn đã định dạng sẵn (vd. ngày từ `FormatStyle`) — không qua String Catalog.
    init(overlineVerbatim: String) {
        kind = .overline(Text(verbatim: overlineVerbatim))
    }

    /// - Parameter subtitle: chuỗi đã định dạng/bản địa hoá sẵn (vd. ngày từ `FormatStyle`).
    init(_ title: LocalizedStringKey, subtitle: String? = nil) {
        kind = .title(title, subtitle: subtitle)
    }

    init(japanese: String, english: LocalizedStringKey) {
        kind = .bilingual(japanese: japanese, english: english)
    }

    var body: some View {
        Group {
            switch kind {
            case .overline(let text):
                text
                    .shoTextStyle(.uiOverline)
                    .foregroundStyle(Color.sho.textSecondary)
            case .title(let title, let subtitle):
                VStack(spacing: 0) {
                    Text(title)
                        .shoTextStyle(.uiBodyStrong)
                        .foregroundStyle(Color.sho.textPrimary)
                    if let subtitle {
                        Text(verbatim: subtitle)
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textSecondary)
                    }
                }
            case .bilingual(let japanese, let english):
                HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                    Text(verbatim: japanese)
                        .shoTextStyle(.jpTitle)
                        .foregroundStyle(Color.sho.textPrimary)
                    Text(english)
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textSecondary)
                }
            }
        }
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

#Preview {
    VStack(spacing: Spacing.xxl) {
        TopBarTitle(overline: "Word of the day")
        TopBarTitle(overlineVerbatim: "Sun, Nov 15")
        TopBarTitle("New entry", subtitle: "Sunday, November 15")
        TopBarTitle(japanese: "復習", english: "Review")
    }
    .padding(Spacing.xxl)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.sho.bgApp)
}
