# ShoInk — Roadmap (vibe code theo đợt)

Claude viết code, chủ dự án duyệt. Mỗi đợt: **phạm vi → code → build sạch + test → Simulator + ảnh so với design → góp ý → chấp nhận → commit → tick**.

| Phase | Nội dung | Nhánh | Trạng thái |
|---|---|---|---|
| **1. Frontend** | Design system, khung app, 12 màn, dữ liệu giả | `feature/phase_1_frontend` | 🔵 Đang làm (B0–B8, B10–B15 đã code + commit, chờ duyệt; còn B9 hoàn thiện + Motion M1–M4) |
| **2. Data & Logic** | Data đóng gói thật, nét KanjiVG, chấm nét, SRS, SwiftData | `feature/phase-2-data` | ⚪ |
| **3. Backend & tích hợp** | Sign in with Apple, CloudKit, serverless dịch nhật ký | `feature/phase-3-backend` | ⚪ |
| **4. Hoàn thiện & phát hành** | Tiếng Việt, accessibility, tối ưu, App Store | `feature/phase-4-release` | ⚪ |

> **👉 Đợt tiếp theo:** chủ dự án chạy Xcode (build + ⌘U, 94 test) và **duyệt dồn** B10–B15 (+ B12, M3a, M0) → hoàn tất `B9` (hàng "Show introduction again" ở Me, rà String Catalog, §7 #6–#12, rà kiến trúc) → Motion `M1`.
>
> Tiến trình chi tiết: `Docs/PHASE1_PROGRESS.md` (cập nhật 2026-12-07).

---

## Phase 1 — Frontend (dữ liệu giả)

Đã có trước khi chuyển sang vibe code: 3 font + `FontRegistrar`, `Color+Sho` (primitive + semantic), cấu trúc thư mục, String Catalog rỗng.

- [x] **B0 · Dọn dẹp** — xoá `Persistence.swift` + `Fonts.swift` rỗng, commit icon sáng `AppIcon-1024.png`, thêm `.swift-format`, khoá giao diện sáng, sửa log lỗi font.
- [x] **B1 · Tokens** — `Font+Sho` (21 kiểu, Preview tự có font), `Spacing`, `Radius`, `Shadow`, `DesignSystemGallery`.
- [x] **B2 · Components 1** — `ShoIcon`, `ShoButton` (+ On Brand), `ShoIconButton`, `ShoChip`, `ShoCard`, `TopBar`.
- [x] **B3 · Components 2** — Segmented, Toggle, LevelPill, ProgressBar, RepetitionDots, SessionProgress, HankoSeal, ShippoBackground, SunMotif, FloatingTabBar.
- [x] **B4 · Khung app + mock** — `AppTab`, `Route`, `Router`, `MainTabView`, `AppContainer`, `RootView`; Models; protocol repository + mock; `PreviewData`.
- [x] **B5 · Màn 1** — Sign in, Today, Word of the day (+ `SpeechService` đọc thật).
- [x] **B6 · Màn 2** — Writing (ô vẽ tay, Trace/Guided/Free, tool pill), Copy the phrase.
- [x] **B7 · Màn 3** — Review, Session complete, Notebook.
- [x] **B8 · Màn 4** — Journal list, New entry (dịch giả lập), Entry in Japanese (furigana), Me & settings.
- [ ] **M0–M4 · Motion** — xem `Docs/MOTION_PLAN.md` (M0 spec HTML đã vẽ, chờ duyệt; M1–M4 chưa code).
- [ ] **B10 · Today + streak** — đưa lịch con dấu tháng (streak) từ Notebook về cuối màn Today. *(đã code 2026-12-04, chờ duyệt)* → 2026-12-06: bỏ thẻ lịch + hàng Review khỏi Daily, streak gọn trong header (`StreakBadge`: 🔥 + số, xám khi chưa xong); thẻ Word/Phrase gọn dạng thẻ mù (chạm lật), bỏ "See today's seal", mục Recent (Learn), màn ăn mừng streak trước Session complete. Bỏ luôn nút Continue ở Daily (5c1a82b). *(đã commit, chờ duyệt)*
- [ ] **B11 · Notebook** — thanh tìm kiếm (gõ tiếng Anh/kana/kanji/romaji → từ tiếng Nhật); 3 thẻ số liệu words / characters / phrases là bộ chọn mục (thẻ chọn nền Ai), nội dung đổi theo mục; chạm từ / ký tự → bottom sheet chi tiết + "Learn to write" → luyện viết từ đó; chạm câu → chép câu. *(đã code 2026-12-04, chờ duyệt)* → 2026-12-06: chi tiết từ thành **màn toàn màn hình** `Features/WordDetail` (mở từ mọi chỗ chạm từ: Notebook, Deck, Quiz qua `Router`), không còn dùng bottom sheet.
- [ ] **B12 · Splash** — màn splash nền trắng chạy animation Lottie `ShoInkSplash.json` (nét bút + mặt trời) rồi vào Today hoặc Sign in; thêm thư viện `lottie-spm` (SPM). *(đã code 2026-12-04, chờ duyệt)*
- [ ] **M3a · Loading & kéo để tải lại** — `InkLoader` (vòng ensō 円相) thay spinner ở mọi `ShoLoadingView` (chỉ hiện khi tải > 300 ms); `.shoRefreshable` tự vẽ: kéo xuống nét ensō vẽ dần, đủ ngưỡng rung nhẹ, thả tay vòng quay tới khi tải xong — Today, Journal, Notebook. Sửa mặt trời các tab không sát pin trên máy tai thỏ (`ScreenSun`). *(đã code 2026-12-04, chờ duyệt)*
- [ ] **B13 · Cấu trúc tab mới** — `AppTab` daily/learn/notebook/journal/me; tab Learn trống (giống màn gốc Notebook, "Coming soon"); phiên ngày 3 bước (New word → Write → Copy), Review thành route push **chỉ trong Notebook** (card "Due for review" / hàng "Review" đầu màn), không thuộc phiên; Today → Daily (毎日), Learn 学ぶ. *(đã commit `a715021` 2026-12-04, tab bar vẽ lại `afee7b3`; còn spec HTML tab bar; chờ duyệt)* Chi tiết `SCREEN_FLOWS.md` §0.3.
- [ ] **B14 · Onboarding** — 5 màn toàn màn hình trước Sign in, chỉ lần đầu (cờ theo máy `AppPreferencesRepository`); cảnh animation SwiftUI (Welcome 日 + mặt trời, phiên 3 bước + con dấu 完, ngón tay vẽ 木 theo thứ tự nét, thẻ ôn lật, nhật ký Anh → Nhật); chọn cấp JLPT chuyển từ Sign in sang màn cuối. *(đã commit `657c4bf` 2026-12-04, chờ duyệt; spec HTML bỏ qua theo yêu cầu làm luôn; còn: hàng "Show introduction again" ở Me — code chưa có)* Chi tiết `ONBOARDING_PLAN.md`.
- [ ] **B15 · Learn: Flashcards + Quiz** — tab Learn: tổng quan known/learning/new, danh sách bộ từ (deck), Deck detail, Flashcards (lật thẻ, vuốt Know / Still learning, lượt lặp lại), Quiz 4 đáp án (4 dạng câu hỏi, đáp án nhiễu thông minh); `LearnRepository` + mock `decks[]` / `studyProgress[]`; Logic `StudyProgress`, `QuizGenerator`, `FlashcardRound`, `QuizRun` có test. Code trên nhánh riêng `feature/B15_learn-flashcard-quiz`, đã merge vào `feature/phase_1_frontend` (2026-12-06). *(đã code 2026-12-06, chờ duyệt; test Learn qua)* Chi tiết `LEARN_PLAN.md`.
- [ ] **B9 · Hoàn thiện** — điều hướng đủ 12 màn, chuỗi UI vào String Catalog, test ViewModel, rà kiến trúc → PR vào `develop`. *(đang làm: luồng phiên §7 #1–#5, test target `ShoInkTests` + scheme chia sẻ, plural — đã commit cùng B13; 2026-12-07 có 94 test (Logic, Router, Mock repository, ViewModel). Còn: §7 #6–#12, rà String Catalog/chuỗi cứng, rà kiến trúc, PR)*

## Phase 2 — Data & Logic
- [ ] **C1** Script build data (`tools/`, Python): KanjiVG + jmdict-simplified + kanji-data → `Resources/BundledData`.
- [ ] **C2** `BundledDataStore` + repository thật + `DailyPicker` (test).
- [ ] **C3** Parse path KanjiVG → `Path`, animate thứ tự nét (Word, Writing).
- [ ] **C4** `StrokeMatcher` (test) gắn vào Writing, ngưỡng Gentle/Standard/Strict.
- [ ] **C5** `SRSScheduler` (test) gắn vào Review.
- [ ] **C6** SwiftData (cấu hình sẵn CloudKit private DB): tiến độ, streak, lịch con dấu, nhật ký.
- [ ] **C7** 365 câu + thông báo nhắc học buổi sáng.

## Phase 3 — Backend & tích hợp
- [ ] **D1** Thiết kế API dịch nhật ký.
- [ ] **D2** Serverless dịch nhật ký (giữ API key LLM phía server).
- [ ] **D3** `Core/Networking`: `APIClient`, `Endpoint`, `AppError`.
- [ ] **D4** Sign in with Apple thật.
- [ ] **D5** Đồng bộ CloudKit.
- [ ] **D6** Cấu hình Dev/Prod, xử lý offline.

## Phase 4 — Hoàn thiện & phát hành
- [ ] **E1** Tiếng Việt (UI + nội dung học).
- [ ] **E2** Accessibility (VoiceOver, Dynamic Type, tương phản).
- [ ] **E3** Subset font (giảm ~48 MB).
- [ ] **E4** Hiệu năng ô viết, tải data.
- [ ] **E5** Màn Credits & data licenses.
- [ ] **E6** Privacy policy, metadata, ảnh App Store.
- [ ] **E7** TestFlight → phát hành.
