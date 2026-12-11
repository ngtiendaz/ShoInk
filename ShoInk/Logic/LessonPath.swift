import Foundation

/// Trạng thái một bài / chương trên lộ trình Learn.
enum LessonState: String, Hashable, Sendable {
    /// Đã học xong.
    case done
    /// Bài kế (bài đầu tiên chưa xong) / chương chứa bài kế.
    case current
    /// Chưa mở — phải xong các bài trước.
    case locked
}

/// Luật lộ trình Learn (PIVOT_PLAN §3.1): học lần lượt chương → bài; bài kế là bài đầu tiên chưa xong,
/// mọi bài chưa xong sau nó bị khoá. Bài đã xong luôn là `.done` (kể cả khi được đánh dấu qua test xếp lớp).
enum LessonPath {
    /// Trạng thái của mọi bài trong `chapters` (theo thứ tự chương rồi bài).
    static func states(chapters: [Chapter], completed: Set<Lesson.ID>) -> [Lesson.ID: LessonState] {
        var result: [Lesson.ID: LessonState] = [:]
        var foundCurrent = false
        for lesson in chapters.flatMap(\.lessons) {
            if completed.contains(lesson.id) {
                result[lesson.id] = .done
            } else if !foundCurrent {
                result[lesson.id] = .current
                foundCurrent = true
            } else {
                result[lesson.id] = .locked
            }
        }
        return result
    }

    /// Chương: xong hết → `.done`; còn bài chưa xong mà có bài đang mở / đã xong → `.current`; còn lại `.locked`.
    static func chapterState(_ chapter: Chapter, states: [Lesson.ID: LessonState]) -> LessonState {
        let items = chapter.lessons.map { states[$0.id] ?? .locked }
        if !items.isEmpty, items.allSatisfy({ $0 == .done }) { return .done }
        return items.contains(.current) ? .current : .locked
    }

    /// Chữ trên nút bài: bài thường = số thứ tự (trong chương, chỉ đếm bài thường) bằng chữ số Nhật;
    /// checkpoint = 関; bài kiểm tra chương = 試.
    static func glyphs(for chapter: Chapter) -> [Lesson.ID: String] {
        var result: [Lesson.ID: String] = [:]
        var ordinal = 0
        for lesson in chapter.lessons {
            switch lesson.kind {
            case .lesson:
                ordinal += 1
                result[lesson.id] = numeral(ordinal)
            case .checkpoint: result[lesson.id] = checkpointGlyph
            case .chapterTest: result[lesson.id] = chapterTestGlyph
            }
        }
        return result
    }

    /// Số thứ tự của bài thường trong chương (1, 2…); checkpoint / bài kiểm tra → `nil`.
    static func ordinals(for chapter: Chapter) -> [Lesson.ID: Int] {
        var result: [Lesson.ID: Int] = [:]
        var ordinal = 0
        for lesson in chapter.lessons where lesson.kind == .lesson {
            ordinal += 1
            result[lesson.id] = ordinal
        }
        return result
    }

    static let checkpointGlyph = "関"
    static let chapterTestGlyph = "試"

    /// Chữ số Nhật 1…99 (一, 十, 十二, 二十, 九十九); ngoài khoảng → chữ số Ả Rập.
    static func numeral(_ value: Int) -> String {
        guard (1...99).contains(value) else { return String(value) }
        let digits = ["", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
        let tens = value / 10
        let ones = value % 10
        let tensPart = tens == 0 ? "" : (tens == 1 ? "十" : digits[tens] + "十")
        return tensPart + digits[ones]
    }
}
