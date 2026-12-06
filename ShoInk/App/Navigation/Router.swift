import Observation
import SwiftUI

/// Điều hướng cấp app: tab đang chọn + stack riêng cho từng tab.
@Observable
final class Router {
    var selectedTab: AppTab = .daily
    /// 7 · Session complete trình bày toàn màn hình (fullScreenCover) từ bất kỳ đâu (SCREEN_FLOWS §7 #4).
    var isSessionCompletePresented = false
    /// Màn ăn mừng streak hiện trước Session complete — chỉ khi vừa xong bước cuối hôm nay (giữ được chuỗi).
    private(set) var celebratesStreak = false
    /// Chi tiết từ toàn màn hình, mở từ bất kỳ tab nào khi chạm vào một từ (`showWord`).
    var presentedWord: WordDetailItem?
    private var paths: [AppTab: [Route]] = [:]

    func path(for tab: AppTab) -> Binding<[Route]> {
        Binding(
            get: { self.paths[tab] ?? [] },
            set: { self.paths[tab] = $0 }
        )
    }

    func isAtRoot(_ tab: AppTab) -> Bool {
        (paths[tab] ?? []).isEmpty
    }

    /// Push vào stack của tab đang mở.
    func push(_ route: Route) {
        paths[selectedTab, default: []].append(route)
    }

    func pop() {
        guard paths[selectedTab]?.isEmpty == false else { return }
        paths[selectedTab]?.removeLast()
    }

    /// Bỏ màn trên cùng rồi push màn mới (vd. Writing → Phrase không cần quay lại Writing).
    func replaceTop(with route: Route) {
        if paths[selectedTab]?.isEmpty == false {
            paths[selectedTab]?.removeLast()
        }
        push(route)
    }

    func popToRoot(_ tab: AppTab? = nil) {
        paths[tab ?? selectedTab] = []
    }

    /// Chuyển tab; `resetStack` = quay về màn gốc của tab đó.
    func select(_ tab: AppTab, resetStack: Bool = false) {
        if resetStack { paths[tab] = [] }
        selectedTab = tab
    }

    /// Chuyển tab rồi push (vd. Session complete → Journal › New entry).
    func open(_ route: Route, in tab: AppTab) {
        paths[tab] = [route]
        selectedTab = tab
    }

    // MARK: Chi tiết từ

    /// Mở chi tiết từ toàn màn hình (chạm vào từ ở Notebook, Learn, Quiz…).
    func showWord(_ id: Word.ID) {
        presentedWord = WordDetailItem(id: id)
    }

    func dismissWord() {
        presentedWord = nil
    }

    /// Đóng chi tiết từ rồi push vào stack tab đang mở (vd. "Learn to write" → Writing).
    func dismissWord(thenPush route: Route) {
        presentedWord = nil
        push(route)
    }

    func reset() {
        presentedWord = nil
        paths = [:]
        selectedTab = .daily
        isSessionCompletePresented = false
        celebratesStreak = false
    }

    // MARK: Phiên học hằng ngày

    /// Đi tới **bước chưa xong kế tiếp** của phiên hôm nay (SCREEN_FLOWS §7 #2–#5), từ bất kỳ màn nào: các bước
    /// mở trong stack Daily (Back về Daily); đủ 3 bước → về Daily rồi mở Session complete toàn màn hình.
    /// Ôn tập không thuộc phiên — mở riêng từ Notebook (`Route.review`).
    /// - Parameter celebratesStreak: `true` khi phiên **vừa** đủ 3 bước (màn bước cuối gọi) → hiện màn ăn mừng
    ///   streak trước Session complete; mở lại Session complete theo đường khác thì không.
    func continueSession(_ session: DailySession, celebratesStreak: Bool = false) {
        switch session.currentStep {
        case .newWord:
            open(.word(id: session.wordId), in: .daily)
        case .write:
            paths[.daily] = [.word(id: session.wordId), .writing(wordId: session.wordId)]
            selectedTab = .daily
        case .copy:
            open(.phrase(id: session.phraseId), in: .daily)
        case nil:
            paths[.daily] = []
            selectedTab = .daily
            self.celebratesStreak = celebratesStreak
            isSessionCompletePresented = true
        }
    }

    /// Xong màn ăn mừng streak → sang Session complete (cùng fullScreenCover).
    func finishStreakCelebration() {
        celebratesStreak = false
    }

    /// Đóng Session complete: về Daily (màn gốc).
    func dismissSessionComplete() {
        isSessionCompletePresented = false
        celebratesStreak = false
        paths[.daily] = []
        selectedTab = .daily
    }

    /// Đóng Session complete rồi mở một màn ở tab khác (vd. Journal › New entry).
    func dismissSessionComplete(thenOpen route: Route, in tab: AppTab) {
        isSessionCompletePresented = false
        celebratesStreak = false
        paths[.daily] = []
        open(route, in: tab)
    }
}
