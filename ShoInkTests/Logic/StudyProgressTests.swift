import Testing

@testable import ShoInk

/// LEARN_PLAN §4.
struct StudyProgressTests {
    @Test(arguments: StudyStatus.allCases)
    func flashcardKnowAlwaysMarksKnown(_ current: StudyStatus) {
        #expect(StudyProgress.next(current, after: .flashcardKnow) == .known)
    }

    @Test(arguments: StudyStatus.allCases)
    func stillLearningAndWrongAnswersMarkLearning(_ current: StudyStatus) {
        #expect(StudyProgress.next(current, after: .flashcardStillLearning) == .learning)
        #expect(StudyProgress.next(current, after: .quizWrong) == .learning)
    }

    @Test func quizCorrectNeedsTwoStepsFromNew() {
        let afterFirst = StudyProgress.next(.new, after: .quizCorrect)
        #expect(afterFirst == .learning)
        #expect(StudyProgress.next(afterFirst, after: .quizCorrect) == .known)
        #expect(StudyProgress.next(.known, after: .quizCorrect) == .known)
    }
}
