import Foundation

extension Phrase.Kind {
    /// Tên loại câu hiển thị trên UI ("Proverb") — một nguồn duy nhất cho Today và Phrase.
    var title: LocalizedStringResource {
        switch self {
        case .kotowaza: LocalizedStringResource("Proverb", comment: "Phrase kind: ことわざ")
        case .yojijukugo: LocalizedStringResource("Four-character idiom", comment: "Phrase kind: 四字熟語")
        case .quote: LocalizedStringResource("Saying", comment: "Phrase kind: famous quote / saying")
        }
    }
}
