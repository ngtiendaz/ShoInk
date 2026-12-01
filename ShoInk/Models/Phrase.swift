import Foundation

/// Câu của ngày: ことわざ, 四字熟語 hoặc câu nói hay.
struct Phrase: Identifiable, Hashable, Sendable {
    enum Kind: String, Hashable, Sendable {
        case kotowaza, yojijukugo, quote
    }

    let id: String
    let text: String
    let reading: String
    let romaji: String
    let kind: Kind
    let meanings: Localized<[String]>
    let explanation: Localized<String>
    let characters: [String]
}
