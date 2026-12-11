import SwiftUI

/// 20 icon của Figma (trang Assets) → SF Symbols weight regular.
/// Dùng: `ShoIcon.back.image` hoặc `ShoIconView(.back, size: ShoSize.iconLarge)`.
enum ShoIcon: String, CaseIterable, Sendable {
    // Hành động
    case next          // arrow.right
    case back          // chevron.left
    case forward       // chevron.right
    case up            // chevron.up (Learn › nút quay về bài hôm nay, 2026-12-11)
    case down          // chevron.down
    case close         // xmark
    case check         // checkmark
    case add           // plus
    case save          // bookmark
    case listen        // speaker.wave.1
    case edit          // pencil
    case undo          // arrow.uturn.backward
    case play          // play
    case clear         // trash
    case hint          // lightbulb
    case info          // info.circle
    case search        // magnifyingglass
    case review        // arrow.counterclockwise (ôn tập — không còn là tab, 2026-12-04)
    case flashcards    // rectangle.on.rectangle.angled (Learn › Flashcards, 2026-12-06)
    case quiz          // checklist (Learn › Quiz, 2026-12-06)
    case call          // phone (gọi thoại với Daru — AI, 2026-12-10)
    case streak        // flame (thẻ streak ở Daily, 2026-12-10)
    case lock          // lock.fill (cấp JLPT chưa mở ở Notebook, 2026-12-11)

    // Tab bar
    case tabDaily
    case tabLearn
    case tabNotebook
    case tabDictionary
    case tabJournal
    case tabMe

    var systemName: String {
        switch self {
        case .next: "arrow.right"
        case .back: "chevron.left"
        case .forward: "chevron.right"
        case .up: "chevron.up"
        case .down: "chevron.down"
        case .close: "xmark"
        case .check: "checkmark"
        case .add: "plus"
        case .save: "bookmark"
        case .listen: "speaker.wave.1"
        case .edit: "pencil"
        case .undo: "arrow.uturn.backward"
        case .play: "play"
        case .clear: "trash"
        case .hint: "lightbulb"
        case .info: "info.circle"
        case .search: "magnifyingglass"
        case .review: "arrow.counterclockwise"
        case .flashcards: "rectangle.on.rectangle.angled"
        case .quiz: "checklist"
        case .call: "phone"
        case .streak: "flame"
        case .lock: "lock.fill"
        case .tabDaily: "smallcircle.filled.circle"
        case .tabLearn: "square.stack"
        case .tabDictionary: "text.magnifyingglass"
        case .tabJournal: "pencil"
        case .tabNotebook: "book.closed"
        case .tabMe: "person"
        }
    }

    /// Bản "đã chọn" (tab đang mở, bookmark đã lưu).
    var filledSystemName: String {
        switch self {
        case .save: "bookmark.fill"
        case .tabLearn: "square.stack.fill"
        case .tabNotebook: "book.closed.fill"
        case .tabMe: "person.fill"
        case .play: "play.fill"
        case .call: "phone.fill"
        case .streak: "flame.fill"
        default: systemName
        }
    }

    var image: Image { Image(systemName: systemName) }
}

/// Icon theo kích thước Figma (16/20/24), nét regular.
struct ShoIconView: View {
    let icon: ShoIcon
    var size: CGFloat = ShoSize.iconLarge
    var filled = false

    init(_ icon: ShoIcon, size: CGFloat = ShoSize.iconLarge, filled: Bool = false) {
        self.icon = icon
        self.size = size
        self.filled = filled
    }

    var body: some View {
        Image(systemName: filled ? icon.filledSystemName : icon.systemName)
            .font(.system(size: size * 0.8, weight: .regular))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

#Preview {
    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: Spacing.md) {
        ForEach(ShoIcon.allCases, id: \.self) { icon in
            VStack(spacing: Spacing.xxs) {
                ShoIconView(icon).foregroundStyle(Color.sho.iconPrimary)
                Text(verbatim: icon.rawValue).font(.sho.uiFurigana).foregroundStyle(Color.sho.textSecondary)
            }
        }
    }
    .padding()
    .background(Color.sho.bgApp)
}
