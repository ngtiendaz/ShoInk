import Foundation
import Observation

/// Me › Credits & data licenses — nguồn dữ liệu và font kèm giấy phép (bắt buộc với dữ liệu CC BY-SA).
@Observable
@MainActor
final class CreditsViewModel {
    struct Credit: Identifiable {
        /// Tên riêng — không dịch.
        let name: String
        /// Dùng để làm gì (chuỗi UI).
        let purpose: LocalizedStringResource
        /// Tác giả / đơn vị giữ bản quyền — không dịch.
        let holder: String?
        /// Tên giấy phép — không dịch.
        let license: String

        var id: String { name }
    }

    let dataSources: [Credit] = [
        Credit(name: "KanjiVG", purpose: "Stroke order data", holder: "© Ulrich Apel", license: "CC BY-SA 3.0"),
        Credit(
            name: "JMdict / KANJIDIC2", purpose: "Dictionary and kanji data",
            holder: "Electronic Dictionary Research and Development Group", license: "CC BY-SA 4.0"),
        Credit(name: "kanji-data", purpose: "JLPT levels", holder: nil, license: "MIT"),
        Credit(name: "Kanjium", purpose: "Pitch accent", holder: nil, license: "CC BY-SA 4.0"),
        Credit(name: "Tatoeba", purpose: "Example sentences", holder: nil, license: "CC BY 2.0 FR"),
        Credit(name: "Wiktionary", purpose: "Proverbs", holder: nil, license: "CC BY-SA"),
    ]

    let fonts: [Credit] = [
        Credit(name: "Shippori Mincho", purpose: "Japanese text", holder: nil, license: "SIL Open Font License 1.1"),
        Credit(name: "Klee One", purpose: "Handwriting models", holder: nil, license: "SIL Open Font License 1.1"),
        Credit(
            name: "Zen Kaku Gothic New", purpose: "Interface text", holder: nil, license: "SIL Open Font License 1.1"),
    ]

    private let router: Router

    init(router: Router) {
        self.router = router
    }

    func back() {
        router.pop()
    }
}
