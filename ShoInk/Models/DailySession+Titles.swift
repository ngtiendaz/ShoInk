import Foundation

extension DailySession {
    /// Nhãn nút "đi tiếp" theo bước chưa xong kế tiếp (SCREEN_FLOWS §7 #3, #5); đủ 3 bước → xem con dấu.
    /// Một nguồn duy nhất cho Today, Copy the phrase và Review.
    static func continueTitle(for next: StepKind?) -> LocalizedStringResource {
        switch next {
        case .newWord:
            LocalizedStringResource("Continue: New word", comment: "Session CTA: go to the next unfinished step")
        case .write:
            LocalizedStringResource("Continue: Write", comment: "Session CTA: go to the next unfinished step")
        case .copy:
            LocalizedStringResource("Continue: Copy", comment: "Session CTA: go to the next unfinished step")
        case nil:
            LocalizedStringResource("See today's seal", comment: "Session CTA: all steps done, open Session complete")
        }
    }
}
