import CoreGraphics
import Foundation
import Observation

/// 6 · Review — phiên ôn SRS: viết lại từ theo trí nhớ → xem đáp án → tự đánh giá Again/Hard/Good/Easy.
@Observable
@MainActor
final class ReviewViewModel {
    /// Một thẻ trong phiên: thẻ SRS + từ + ký tự (có nét chữ).
    struct Item: Identifiable, Hashable {
        var id: ReviewCard.ID { card.id }
        let card: ReviewCard
        let word: Word
        let characters: [Kanji]

        var meaning: String { word.meanings.joined }
    }

    enum Phase {
        case loading
        /// Không có thẻ đến hạn.
        case empty
        case reviewing
        /// Đã ôn hết thẻ của phiên (phiên ngày chưa đủ 4 bước).
        case finished(wordsReviewed: Int)
        case failed(AppError)
    }

    private(set) var phase: Phase = .loading
    private(set) var items: [Item] = []
    private(set) var currentIndex = 0
    private(set) var isRevealed = false
    private(set) var isRating = false
    private(set) var intervals: [ReviewRating: TimeInterval] = [:]
    /// Mực người dùng cho từng ký tự của thẻ hiện tại (điểm chuẩn hoá 0…1).
    var ink: [[[CGPoint]]] = []

    private let reviews: any ReviewRepository
    private let words: any WordRepository
    private let sessions: any SessionRepository
    private let router: Router
    private let now: () -> Date
    private var accuracies: [Double] = []
    private var hasLoaded = false

    init(
        reviews: any ReviewRepository,
        words: any WordRepository,
        sessions: any SessionRepository,
        router: Router,
        now: @escaping () -> Date = { .now }
    ) {
        self.reviews = reviews
        self.words = words
        self.sessions = sessions
        self.router = router
        self.now = now
    }

    // MARK: - Derived state

    var isTabSelected: Bool { router.selectedTab == .review }

    var isInSession: Bool {
        if case .reviewing = phase { return true }
        return false
    }

    var currentItem: Item? { items.indices.contains(currentIndex) ? items[currentIndex] : nil }
    /// Vị trí 1-based của thẻ đang ôn ("4 / 12").
    var position: Int { min(currentIndex + 1, items.count) }
    var total: Int { items.count }
    var progress: Double { total == 0 ? 0 : Double(position) / Double(total) }

    /// Độ chính xác thứ tự nét của thẻ hiện tại.
    // Phase 1: StrokeMatcher (C4) — tạm dùng giá trị giả chung.
    var strokeAccuracy: Double { StrokeCheckPlaceholder.accuracy }

    let ratings = ReviewRating.allCases

    /// "1 min", "10 min", "2 days"…
    func intervalLabel(for rating: ReviewRating) -> String? {
        guard let seconds = intervals[rating] else { return nil }
        return Duration.seconds(seconds).formatted(
            .units(allowed: [.days, .hours, .minutes], width: .abbreviated, maximumUnitCount: 1))
    }

    // MARK: - Actions

    /// Gọi khi màn xuất hiện / tab Review được chọn lại. Không reset phiên đang dở.
    func appear() async {
        if isInSession { return }
        if hasLoaded && !isTabSelected { return }
        await load()
    }

    func load() async {
        hasLoaded = true
        if items.isEmpty { phase = .loading }
        do {
            let cards = try await reviews.dueCards(on: now())
            guard !cards.isEmpty else {
                items = []
                phase = .empty
                return
            }
            let cardWords = try await words.words(ids: cards.map(\.wordId))
            let wordsById = Dictionary(cardWords.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            let uniqueCharacters = Array(Set(cardWords.flatMap(\.characters)))
            let kanji = try await words.characters(uniqueCharacters)
            let kanjiByCharacter = Dictionary(kanji.map { ($0.character, $0) }, uniquingKeysWith: { first, _ in first })

            let loaded = cards.compactMap { card -> Item? in
                guard let word = wordsById[card.wordId] else { return nil }
                return Item(card: card, word: word, characters: word.characters.compactMap { kanjiByCharacter[$0] })
            }
            guard !loaded.isEmpty else {
                items = []
                phase = .empty
                return
            }
            items = loaded
            accuracies = []
            await show(index: 0)
            phase = .reviewing
        } catch {
            phase = .failed(error as? AppError ?? .unknown)
        }
    }

    func clearInk() {
        ink = ink.map { _ in [] }
    }

    func reveal() {
        isRevealed = true
    }

    func rate(_ rating: ReviewRating) async {
        guard let item = currentItem, isRevealed, !isRating else { return }
        isRating = true
        defer { isRating = false }
        do {
            let accuracy = strokeAccuracy
            try await reviews.rate(cardId: item.card.id, rating: rating, strokeAccuracy: accuracy, at: now())
            accuracies.append(accuracy)
            if currentIndex + 1 < items.count {
                await show(index: currentIndex + 1)
            } else {
                try await finishSession()
            }
        } catch {
            phase = .failed(error as? AppError ?? .unknown)
        }
    }

    /// Đóng phiên (giữ tiến độ: thẻ đã chấm đã được lưu, phiên dở tiếp tục khi quay lại).
    func close() {
        router.select(.today)
    }

    func backToToday() {
        router.select(.today)
    }

    // MARK: - Private

    private func show(index: Int) async {
        currentIndex = index
        isRevealed = false
        ink = Array(repeating: [], count: items[index].characters.count)
        intervals = (try? await reviews.nextIntervals(for: items[index].card.id)) ?? [:]
    }

    private func finishSession() async throws {
        let today = now()
        let wordsReviewed = items.count
        let charactersWritten = items.reduce(0) { $0 + $1.characters.count }
        let averageAccuracy = accuracies.isEmpty ? nil : accuracies.reduce(0, +) / Double(accuracies.count)
        try await sessions.recordActivity(
            charactersWritten: charactersWritten, wordsReviewed: wordsReviewed, strokeAccuracy: averageAccuracy,
            on: today)
        try await sessions.updateStep(.review, status: .done, progress: nil, on: today)
        let session = try await sessions.session(on: today)
        items = []
        phase = .finished(wordsReviewed: wordsReviewed)
        if session.isComplete {
            router.push(.sessionComplete)
        }
    }
}
