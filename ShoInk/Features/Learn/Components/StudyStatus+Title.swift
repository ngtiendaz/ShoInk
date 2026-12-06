import Foundation

extension StudyStatus {
    /// Nhãn chip trạng thái ở danh sách từ (`nil` = từ mới, không hiện chip).
    var chipTitle: LocalizedStringResource? {
        switch self {
        case .new: nil
        // Dùng chung key "Learning" với tiêu đề danh sách Notebook (cùng chữ), giữ comment bên đó.
        case .learning: LocalizedStringResource("Learning")
        case .known: LocalizedStringResource("Known", comment: "Learn › Deck: word status chip")
        }
    }
}
