import Foundation
import Testing

@testable import ShoInk

struct LessonPathTests {
    private func lesson(_ id: String, _ kind: Lesson.Kind = .lesson) -> Lesson {
        Lesson(
            id: id, kind: kind, japanese: id, title: Localized(["en": id]), wordIds: [], grammar: nil,
            steps: [.newWords], minutes: 5, deckId: nil)
    }

    private func chapter(_ id: String, _ number: Int, _ lessons: [Lesson]) -> Chapter {
        Chapter(id: id, level: .n5, number: number, japanese: id, title: Localized(["en": id]), lessons: lessons)
    }

    private var chapters: [Chapter] {
        [
            chapter("c1", 1, [lesson("a"), lesson("b"), lesson("cp", .checkpoint), lesson("c"), lesson("t", .chapterTest)]),
            chapter("c2", 2, [lesson("d"), lesson("e")]),
        ]
    }

    @Test func firstUnfinishedLessonIsCurrentAndLaterOnesLocked() {
        let states = LessonPath.states(chapters: chapters, completed: ["a", "b"])
        #expect(states["a"] == .done)
        #expect(states["b"] == .done)
        #expect(states["cp"] == .current)
        #expect(states["c"] == .locked)
        #expect(states["d"] == .locked)
    }

    @Test func nothingDoneStartsAtFirstLesson() {
        let states = LessonPath.states(chapters: chapters, completed: [])
        #expect(states["a"] == .current)
        #expect(states.values.filter { $0 == .current }.count == 1)
    }

    @Test func lessonsMarkedDoneLaterStayDone() {
        let states = LessonPath.states(chapters: chapters, completed: ["a", "d"])
        #expect(states["b"] == .current)
        #expect(states["d"] == .done)
        #expect(states["e"] == .locked)
    }

    @Test func everythingDoneHasNoCurrent() {
        let all = Set(chapters.flatMap(\.lessons).map(\.id))
        let states = LessonPath.states(chapters: chapters, completed: all)
        #expect(states.values.allSatisfy { $0 == .done })
    }

    @Test func chapterStateFollowsItsLessons() {
        let states = LessonPath.states(chapters: chapters, completed: ["a", "b", "cp", "c", "t"])
        #expect(LessonPath.chapterState(chapters[0], states: states) == .done)
        #expect(LessonPath.chapterState(chapters[1], states: states) == .current)
        let fresh = LessonPath.states(chapters: chapters, completed: [])
        #expect(LessonPath.chapterState(chapters[1], states: fresh) == .locked)
    }

    @Test func glyphsCountOnlyRegularLessons() {
        let glyphs = LessonPath.glyphs(for: chapters[0])
        #expect(glyphs["a"] == "一")
        #expect(glyphs["b"] == "二")
        #expect(glyphs["cp"] == "関")
        #expect(glyphs["c"] == "三")
        #expect(glyphs["t"] == "試")
        #expect(LessonPath.ordinals(for: chapters[0])["c"] == 3)
        #expect(LessonPath.ordinals(for: chapters[0])["cp"] == nil)
    }

    @Test func japaneseNumerals() {
        #expect(LessonPath.numeral(1) == "一")
        #expect(LessonPath.numeral(10) == "十")
        #expect(LessonPath.numeral(12) == "十二")
        #expect(LessonPath.numeral(20) == "二十")
        #expect(LessonPath.numeral(99) == "九十九")
        #expect(LessonPath.numeral(0) == "0")
    }
}
