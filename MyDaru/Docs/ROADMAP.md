# MyDaru — Roadmap (vibe code theo đợt)

Claude viết code, chủ dự án duyệt. Mỗi đợt: **phạm vi → code → build sạch + test → Simulator + ảnh so với design → góp ý → chấp nhận → commit → tick**.

| Phase | Nội dung | Nhánh | Trạng thái |
|---|---|---|---|
| **1. Frontend** | Design system, khung app, các màn theo hướng lộ trình (pivot 2026-12-09), dữ liệu giả | `feature/phase_1_frontend` | 🔵 Đang làm (B0–B8, B10–B15 đã code; **B16–B22 mới theo pivot**) |
| **2. Data & Logic** | Data đóng gói thật (lộ trình N5, từ điển rút gọn), nét KanjiVG, chấm nét, SRS, SwiftData | `feature/phase-2-data` | ⚪ |
| **3. Backend & tích hợp** | Sign in with Apple, CloudKit, **BE + web admin**, nội dung động, AI, gói trả phí | `feature/phase-3-backend` | ⚪ |
| **4. Hoàn thiện & phát hành** | Tiếng Việt, accessibility, widget, linh vật, tối ưu, App Store | `feature/phase-4-release` | ⚪ |

> **🔀 Pivot 2026-12-09:** app chuyển thành **học tiếng Nhật theo lộ trình** (giữ luyện viết làm điểm khác biệt), tab **Daily · Learn · AI · Dictionary · Notebook**, Me = avatar góc phải, bỏ Journal, không làm luyện đề JLPT. Đặc tả: **`Docs/PIVOT_PLAN.md`**. B10–B15 vẫn chờ duyệt nhưng một phần sẽ bị thay (Daily phiên 3 bước, Learn bộ từ, Journal) — duyệt nhanh phần dùng lại được (Writing, Flashcards, Quiz, Word detail, Review, Onboarding, Splash, Motion).
>
> **👉 Đợt tiếp theo:** chủ dự án trả lời câu hỏi mở `PIVOT_PLAN.md` §12 (ít nhất #1–#2: số phận phiên 3 bước + Copy phrase) → **B16 · Khung tab mới + bỏ Journal** → B17 Learn lộ trình.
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
- [ ] **B12 · Splash** — màn splash nền trắng chạy animation Lottie `MyDaruSplash.json` (nét bút + mặt trời) rồi vào Today hoặc Sign in; thêm thư viện `lottie-spm` (SPM). *(đã code 2026-12-04, chờ duyệt)*
- [ ] **M3a · Loading & kéo để tải lại** — `InkLoader` (vòng ensō 円相) thay spinner ở mọi `ShoLoadingView` (chỉ hiện khi tải > 300 ms); `.shoRefreshable` tự vẽ: kéo xuống nét ensō vẽ dần, đủ ngưỡng rung nhẹ, thả tay vòng quay tới khi tải xong — Today, Journal, Notebook. Sửa mặt trời các tab không sát pin trên máy tai thỏ (`ScreenSun`). *(đã code 2026-12-04, chờ duyệt)*
- [ ] **B13 · Cấu trúc tab mới** — `AppTab` daily/learn/notebook/journal/me; tab Learn trống (giống màn gốc Notebook, "Coming soon"); phiên ngày 3 bước (New word → Write → Copy), Review thành route push **chỉ trong Notebook** (card "Due for review" / hàng "Review" đầu màn), không thuộc phiên; Today → Daily (毎日), Learn 学ぶ. *(đã commit `a715021` 2026-12-04, tab bar vẽ lại `afee7b3`; còn spec HTML tab bar; chờ duyệt)* Chi tiết `SCREEN_FLOWS.md` §0.3.
- [ ] **B14 · Onboarding** — 5 màn toàn màn hình trước Sign in, chỉ lần đầu (cờ theo máy `AppPreferencesRepository`); cảnh animation SwiftUI (Welcome 日 + mặt trời, phiên 3 bước + con dấu 完, ngón tay vẽ 木 theo thứ tự nét, thẻ ôn lật, nhật ký Anh → Nhật); chọn cấp JLPT chuyển từ Sign in sang màn cuối. *(đã commit `657c4bf` 2026-12-04, chờ duyệt; spec HTML bỏ qua theo yêu cầu làm luôn; còn: hàng "Show introduction again" ở Me — code chưa có)* Chi tiết `ONBOARDING_PLAN.md`.
- [ ] **B15 · Learn: Flashcards + Quiz** — tab Learn: tổng quan known/learning/new, danh sách bộ từ (deck), Deck detail, Flashcards (lật thẻ, vuốt Know / Still learning, lượt lặp lại), Quiz 4 đáp án (4 dạng câu hỏi, đáp án nhiễu thông minh); `LearnRepository` + mock `decks[]` / `studyProgress[]`; Logic `StudyProgress`, `QuizGenerator`, `FlashcardRound`, `QuizRun` có test. Code trên nhánh riêng `feature/B15_learn-flashcard-quiz`, đã merge vào `feature/phase_1_frontend` (2026-12-06). *(đã code 2026-12-06, chờ duyệt; test Learn qua)* Chi tiết `LEARN_PLAN.md`.

**Đợt mới theo pivot (2026-12-09)** — thứ tự ưu tiên: Learn + Notebook trước. Chi tiết `PIVOT_PLAN.md`.

- [ ] **B16 · Khung tab mới + dọn Journal** — *(2026-12-10 đã code phần tab bar: 5 tab mới + nút Daruma giữa, avatar Me → push `Route.me`, tab Daru/Dictionary tạm, bỏ nút "Write a journal entry" ở Session complete; **còn**: xoá code Journal)* — `AppTab` daily/learn/ai/dictionary/notebook (AI ở giữa); avatar Me ở top bar màn gốc → mở Me; **xoá Journal** (màn 8–10, route `.journal*`, `JournalRepository` + mock, `user.journal*`, chuỗi, test; "Write a journal entry" ở Session complete); tab AI + Dictionary = màn tạm "Coming soon"; Router: màn dùng chung push vào stack tab hiện tại.
- [ ] **B17 · Learn lộ trình** — Model + mock Level/Unit/Lesson/Checkpoint (N5, 2–3 unit mẫu); `CourseRepository` + mock; màn gốc Learn (level + danh sách unit + %), màn Unit (cây lesson dạng đường, khoá/mở, checkpoint, "jump here"). Bỏ danh sách deck khỏi màn gốc.
- [ ] **B18 · Lesson player** — chạy lần lượt các bước: Flashcards (dùng lại B15), Ngữ pháp (mới), Luyện viết Trace → Guided (dùng lại Writing), Quiz (dùng lại `QuizGenerator`), Nghe viết (Free), Luyện nói (`SFSpeechRecognizer` `ja-JP` so khớp chữ; bước AI phát âm hiện icon khoá), Kết quả (từ vào SRS). Checkpoint/Unit test dùng chung player.
- [ ] **B19 · Notebook sổ tay** — CRUD sổ; bottom sheet "Save to notebook" cuộn ngang (+ Sổ mới, gần nhất đầu, ✓ đã có) dùng ở mọi nơi có từ; màn sổ (danh sách từ, học lại bằng Lesson player, công tắc SRS); số liệu đã học / đang học / hay sai; Review giữ.
- [ ] **B20 · Dictionary** — tra Anh⇄Nhật (mock), Word detail mở rộng (đồng nghĩa/trái nghĩa ẩn khi trống, ví dụ, thứ tự nét + luyện viết, lưu sổ).
- [ ] **B21 · Daily mới** — streak (+ freeze), tiến trình unit, Continue lesson (push Lesson trong stack Daily), thẻ "N words to review" (push Review trong stack Daily), Daily Reading: danh sách + màn đọc (furigana bật/tắt, chạm câu → dịch, chạm từ → nghĩa + lưu sổ, nghe). Phiên 3 bước: theo câu trả lời §12 #1.
- [ ] **B22 · Test xếp lớp + ước tính level** — test thích ứng trong Onboarding (bỏ qua được) + test lại ở Me (cooldown 7 ngày); `Logic/LevelEstimator` (test); Me hiển thị "Recommended: N… · 4 mảng %".
- [ ] **B23 · Tab AI (giao diện tạm)** — màn giới thiệu chat / gọi thoại / luyện viết + paywall mềm, dữ liệu giả; chức năng thật ở Phase 3.

- [ ] **B9 · Hoàn thiện** — điều hướng đủ các màn, chuỗi UI vào String Catalog, test ViewModel, rà kiến trúc → PR vào `develop`. *(đang làm: luồng phiên §7 #1–#5, test target `MyDaruTests` + scheme chia sẻ, plural — đã commit cùng B13; 2026-12-07 có 94 test (Logic, Router, Mock repository, ViewModel). Còn: §7 #6–#12, rà String Catalog/chuỗi cứng, rà kiến trúc, PR)*

## Phase 2 — Data & Logic
- [ ] **C1** Script build data (`tools/`, Python): KanjiVG + jmdict-simplified + kanji-data → `Resources/BundledData`.
- [ ] **C2** `BundledDataStore` + repository thật + `DailyPicker` (test).
- [ ] **C3** Parse path KanjiVG → `Path`, animate thứ tự nét (Word, Writing).
- [ ] **C4** `StrokeMatcher` (test) gắn vào Writing, ngưỡng Gentle/Standard/Strict.
- [ ] **C5** `SRSScheduler` (test) gắn vào Review.
- [ ] **C6** SwiftData (cấu hình sẵn CloudKit private DB): tiến độ, streak, lịch con dấu, nhật ký.
- [ ] **C7** 365 câu + thông báo nhắc học buổi sáng. *(xem lại theo pivot — §12 #1)*
- [ ] **C8** Nội dung lộ trình N5: unit/lesson, ~100 điểm ngữ pháp N5 tự viết, câu ví dụ Tatoeba đã duyệt, ngân hàng câu test xếp lớp N5 + N4.
- [ ] **C9** Từ điển offline rút gọn ~20–30k từ: SQLite + FTS (JMdict, bỏ trường tần suất Halpern), đồng nghĩa/trái nghĩa (Japanese WordNet), pitch (Kanjium).
- [ ] **C10** SwiftData cho tiến độ lộ trình, sổ tay, kết quả test.

## Phase 3 — Backend & tích hợp
- [ ] **D1** Chọn công nghệ BE + web admin; thiết kế API nội dung (có version) + API AI. *(thay "API dịch nhật ký" — Journal đã bỏ)*
- [ ] **D2** Web admin: CRUD Daily Reading / unit / lesson, sinh nháp bằng AI → duyệt → publish.
- [ ] **D7** Proxy AI: chat, voice realtime, chấm phát âm (Gemini Lite) — quota theo gói.
- [ ] **D8** Gói trả phí: StoreKit 2, paywall, App Store Server Notifications → BE.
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
- [ ] **E8** Widget màn hình khoá (từ theo sổ tay, tuỳ chỉnh trong Me).
- [ ] **E9** Linh vật (Daruma — đang tạm dừng, `PIVOT_PLAN.md` §11): thiết kế bộ biểu cảm, animation Rive, icon app mới.
