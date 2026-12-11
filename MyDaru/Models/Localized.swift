import Foundation

/// Nội dung học có bản dịch theo mã ngôn ngữ (`"en"`, `"vi"`…), luôn có `en` làm dự phòng.
/// Xem ARCHITECTURE §3.13.
struct Localized<Value: Hashable & Sendable>: Hashable, Sendable {
    static var fallbackLanguage: String { "en" }

    let values: [String: Value]

    init(_ values: [String: Value]) {
        self.values = values
    }

    /// Bản theo ngôn ngữ hiện tại của app, rơi về `en` nếu thiếu.
    var current: Value? {
        let code = Locale.current.language.languageCode?.identifier ?? Self.fallbackLanguage
        return values[code] ?? values[Self.fallbackLanguage] ?? values.values.first
    }
}

extension Localized where Value == [String] {
    /// Các nghĩa nối bằng dấu phẩy ("tree, wood").
    var joined: String { (current ?? []).joined(separator: ", ") }
}
