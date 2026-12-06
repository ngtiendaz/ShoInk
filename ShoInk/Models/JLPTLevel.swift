import Foundation

/// Cấp JLPT, từ dễ (N5) đến khó (N1).
enum JLPTLevel: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case n5 = "N5"
    case n4 = "N4"
    case n3 = "N3"
    case n2 = "N2"
    case n1 = "N1"

    var id: String { rawValue }

    /// Nhãn hiển thị ("N5"…"N1") — giống nhau ở mọi ngôn ngữ, không cần dịch.
    var label: String { rawValue }
}

extension JLPTLevel {
    /// Nhãn cấp của một nhóm từ: một cấp → "N5"; nhiều cấp → "N3–N1" (dễ → khó). Rỗng → `nil`.
    static func rangeLabel(_ levels: some Sequence<JLPTLevel>) -> String? {
        let present = allCases.filter(Set(levels).contains)
        guard let easiest = present.first, let hardest = present.last else { return nil }
        return easiest == hardest ? easiest.label : "\(easiest.label)–\(hardest.label)"
    }
}
