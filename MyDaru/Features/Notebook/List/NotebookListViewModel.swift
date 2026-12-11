import Foundation
import Observation

/// Notebook › My notebooks (`design/screens/NotebookAll.html`, 2026-12-10): mọi sổ tay người dùng tạo, lưới 2 cột,
/// FAB → sheet "New notebook" (tên bắt buộc + màu bìa; bỏ tên Nhật 2026-12-10). Sổ mới lên đầu lưới.
@Observable @MainActor
final class NotebookListViewModel {
    enum ViewState {
        case loading
        case loaded([UserNotebook])
        case failed(AppError)
    }

    /// Bản nháp trong sheet tạo sổ.
    struct Draft: Equatable {
        var name = ""
        var cover: UserNotebook.Cover = .indigo

        var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    static let maxNameLength = 40

    private(set) var state: ViewState = .loading
    /// Sheet "New notebook" đang mở.
    var isCreating = false
    var draft = Draft() {
        didSet { clampDraft() }
    }
    private(set) var isSaving = false
    private(set) var createError: AppError?

    private let notebooks: any UserNotebookRepository
    private let router: Router

    init(notebooks: any UserNotebookRepository, router: Router, startsCreating: Bool = false) {
        self.notebooks = notebooks
        self.router = router
        self.isCreating = startsCreating
    }

    var canCreate: Bool { !draft.trimmedName.isEmpty && !isSaving }

    var totalWords: Int {
        guard case .loaded(let items) = state else { return 0 }
        return items.reduce(0) { $0 + $1.wordCount }
    }

    func load() async {
        if case .failed = state { state = .loading }
        do {
            state = .loaded(try await notebooks.notebooks())
        } catch {
            state = .failed(error as? AppError ?? .unknown)
        }
    }

    func back() {
        router.pop()
    }

    /// FAB: mở sheet với bản nháp mới.
    func startCreating() {
        draft = Draft()
        createError = nil
        isCreating = true
    }

    func cancelCreating() {
        isCreating = false
    }

    func create() async {
        guard canCreate else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            let notebook = try await notebooks.create(
                name: draft.trimmedName, japaneseName: nil, cover: draft.cover)
            if case .loaded(let items) = state {
                state = .loaded([notebook] + items)
            } else {
                await load()
            }
            isCreating = false
        } catch {
            createError = error as? AppError ?? .unknown
        }
    }

    private func clampDraft() {
        if draft.name.count > Self.maxNameLength { draft.name = String(draft.name.prefix(Self.maxNameLength)) }
    }
}
