import Foundation

/// Từ đang mở ở màn chi tiết toàn màn hình (`Router.presentedWord`, `fullScreenCover(item:)`).
struct WordDetailItem: Identifiable, Hashable {
    let id: Word.ID
}
