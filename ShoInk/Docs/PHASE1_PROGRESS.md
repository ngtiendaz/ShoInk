# Phase 1 — tiến trình (cập nhật 2026-12-07)

Nhánh: `feature/phase_1_frontend` (đã push lên origin). Commit:
- `a76f521` (2026-12-01) — B0–B8: design system, khung app, 12 màn + Credits, mock data.
- `3b430ff` (2026-12-03) — sửa theo review đợt 1 (phần lớn mục A/B bên dưới), thêm `RomajiConverter` (+ test), `StrokeCheckPlaceholder`, `Clock`, component `FlowLayout`/`SectionHeader`/`ShoDivider`/`VerticalText`/`ErrorState`/`ShoLoadingView`, docs `SCREEN_FLOWS.md`, `MOTION_PLAN.md`, spec `Motion*.dc.html`.

## Tổng quan 2026-12-07 (đối chiếu code trên `feature/phase_1_frontend`, working tree sạch)
Mọi đợt đã code đều **đã commit + push**; chưa đợt nào trong B10–B15 được chủ dự án duyệt. Lần rà này chỉ đọc code, **không build / chạy test / chụp Simulator**.

| Hạng mục | Commit | Trạng thái |
|---|---|---|
| **B13** Tab Daily · Learn · Notebook · Journal · Me, phiên 3 bước | `a715021`, `afee7b3` (tab bar vẽ lại) | Đã commit, chờ duyệt. Còn spec HTML tab bar. |
| **B14** Onboarding 5 cảnh + Sign in nền washi | `657c4bf` | Đã commit, chờ duyệt. **Còn:** hàng "Show introduction again" ở Me (chưa có trong `Features/Settings`). |
| **B15** Learn: decks, Flashcards, Quiz | `d3ec1a9`, `c50d99c` | Đã commit, chờ duyệt. Logic `StudyProgress`, `QuizGenerator`, `FlashcardRound`, `QuizRun` + test. Chưa nối SRS (`LEARN_PLAN.md` §9). |
| **B10** Daily (sửa 2026-12-06) | `da1ffad`, `f6798cb`, `ff8c0e8`, `5c1a82b` | Bỏ lịch con dấu + hàng Review khỏi Daily; `StreakBadge` (🔥 + số) trong header; thẻ Word/Phrase dạng thẻ mù `BlindCard` (chạm lật, mặt sau ngang); mục Recent decks (`Logic/RecentDecks` + test); màn `StreakCelebration` trước Session complete (`Logic/StreakWeek` + test); ẩn CTA khi phiên xong, bỏ nút Continue ở Daily. `SealCalendarCard` đã xoá (`Logic/SealCalendar` vẫn còn + test). |
| **B11** Notebook | `2ca707b`, `c50d99c`, `5c1a82b` | Tìm kiếm + bộ chọn mục; thẻ "Due for review" gọn (`ReviewDueCard`). Chi tiết từ chuyển thành **màn toàn màn hình** `Features/WordDetail` (route qua `Router`, mở từ Notebook / Deck / Quiz). `ShoBottomSheet` hiện không còn nơi dùng — **giữ lại** trong DesignSystem để dùng sau (chốt 2026-12-07). |
| **B12** Splash Lottie · **M3a** InkLoader + kéo tải lại · **M4a** mực ô viết | `c049fcb`, `518d960`, `6a7984d` | B12, M3a chờ duyệt; M4a đã duyệt. |
| **B9** Hoàn thiện | cùng B13 + các commit sau | Test target `ShoInkTests`: **94 test** (Logic 13 file, Router, Mock repository, ViewModel Session/Learn/Onboarding). "Continue: <bước>" còn ở Phrase. **Còn:** §7 #6–#12 (`SCREEN_FLOWS.md`), rà chuỗi cứng/String Catalog, rà kiến trúc, PR vào `develop`. |
| **Motion** | — | M0 spec chờ duyệt; M1 (`Motion.swift`, `Haptics`), M2 (toast/overlay), M3 phần còn lại (skeleton, numericText, stagger), M4 khoảnh khắc: **chưa có code**. |

**Việc tiếp theo:** chủ dự án build + ⌘U trên Xcode và duyệt dồn B10–B15 → làm nốt B9 (hàng "Show introduction again", §7 #6–#12, String Catalog) → M1.

## Tổng quan 2026-12-04
| Hạng mục | Trạng thái |
|---|---|
| B0–B8 | Đã code + commit. Các sửa ngày 03/12 **chưa chụp lại Simulator để kiểm**. |
| Danh sách review A/B (bên dưới) | Phần lớn đã sửa trong `3b430ff`; mục nào còn sót sẽ rà lại khi chụp lại 12 màn. |
| M0 (spec Motion) | Đã vẽ, chờ chủ dự án duyệt. M1–M4 chưa code. |
| **B10** Today + lịch con dấu | Đã code 2026-12-04, chờ duyệt. Logic tách ra `Logic/SealCalendar` (+ test); thẻ `Features/Today/Components/SealCalendarCard`. Lịch **đã bỏ khỏi Notebook**. |
| **B11** Notebook tìm kiếm + bộ chọn mục + bottom sheet | Đã code 2026-12-04, chờ duyệt. `Logic/WordSearch` (+ test), `WordRepository.search`, `ShoSearchField`, `StatCard` bấm được, `WordDetailSheet`/`WordDetailViewModel`, `ReviewCard.isKnown` (khoảng ôn ≥ 21 ngày). Test Logic (24) pass qua SwiftPM tạm — project vẫn chưa có test target. Sửa theo góp ý: bottom sheet tự dựng dính đáy (`ShoBottomSheet`), Me có tiêu đề 私, mặt trời Today hạ ngang Notebook/Journal. |
| **B12** Splash (Lottie) | Đã code 2026-12-04, chờ duyệt. Thêm package `lottie-spm` (airbnb, từ 4.5.0) — thư viện ngoài đầu tiên. `Features/Splash/SplashView` chạy `Resources/Animations/ShoInkSplash.json` (2s) trên nền trắng `bgSplash`, trùng launch screen hệ thống; `RootView` phủ splash tới khi animation xong và đã khôi phục phiên đăng nhập → Today / Sign in. Reduce Motion: hiện logo tĩnh 0,7s. |
| **M3a** Loading + kéo để tải lại | Đã code 2026-12-04, chờ duyệt. `InkLoader` / `EnsoStroke` / `EnsoShape` (Core/DesignSystem/Components/States), `ShoLoadingView` dùng InkLoader + trễ 300 ms. `.shoRefreshable(tone:action:)` thay `.refreshable` hệ thống (theo yêu cầu chủ dự án — vòng tròn ensō): Today (Mist trên Ai), Journal, Notebook (bỏ `scrollBounceBehavior(.basedOnSize)` để luôn kéo được). `ScreenSun` + `.readsScreenSafeArea()`: đỉnh mặt trời = safe area − 18 nhưng ≥ 44 từ đỉnh màn → iPhone 12/16e không còn sát pin; Dynamic Island giữ nguyên. Kiểm trên iPhone 12 (sim tạo riêng) + 17 Pro. Skeleton, numericText, stagger, zoom transition (phần còn lại của M3) chưa làm. |
| B9 | Đang làm, **chưa commit, chưa chạy test**. Đã code §7 #1–#5: `SessionRepository.summary(on:)` (bản ghi ngày ghi mỗi lần đổi bước, thay `completeSession`), `Router.continueSession` / `isSessionCompletePresented` (Session complete = fullScreenCover, bỏ `Route.sessionComplete`), nút "Continue: <bước>" ở Today / Phrase / Review (`DailySession.continueTitle`), `ShoButton(_ title: Text, …)`. Thêm test target `ShoInkTests` (host app) + scheme chia sẻ `ShoInk.xcscheme`; test mới: `RouterSessionTests`, `MockSessionRepositoryTests`, `SessionFlowViewModelTests`. Plural cho 8 key trong String Catalog. Đã sửa theo B13 (phiên 3 bước, test viết lại). |
| Câu hỏi luồng phiên (`SCREEN_FLOWS.md` §7) | #1–#5 đã chốt + code (B9). #6–#12 còn mở. |
| **B13** Cấu trúc tab mới | Spec 2026-12-04 (`SCREEN_FLOWS.md` §0): Daily · Learn · Notebook · Journal · Me; Review vào Notebook (route push), phiên 3 bước — Review không thuộc phiên. Đã code + commit 2026-12-04 (chưa chạy test); §0.4 đã chốt (毎日, 学ぶ, `square.stack`). |
| **B14** Onboarding | 2026-12-04: `Features/Onboarding/OnboardingView` + `OnboardingViewModel` + `Scenes/` (5 cảnh), `AppState.onboarding`, `AppPreferencesRepository` (UserDefaults / Mock), Sign in bỏ chọn cấp, `DebugLaunch onboarding`, test `OnboardingFlowTests`. Chưa chạy trên máy. |

## Lịch sử (2026-12-01)
## Đã làm
| Đợt | Nội dung | Trạng thái |
|---|---|---|
| B0 | Khoá giao diện sáng (thêm lại `UIUserInterfaceStyle = Light` — commit `1f92437` đã lỡ xoá), gán icon sáng/tối đúng ô, `.gitignore`, `FontRegistrar` dùng `os.Logger` + gọi nhiều lần an toàn | Xong |
| B1 | `Font+Sho` (21 style + 5 style bổ sung), `Spacing`, `Radius`, `ShoSize`, `Shadow`, `ShoBorder`, `ShoIcon`, `DesignSystemGallery` | Xong |
| B2/B3 + Writing | Components: Buttons, Chips, Cards, Navigation (TopBar, BrandHeader, FloatingTabBar), Rows, Inputs, Feedback, Motifs, Writing (WritingPad, StrokePath parser, StrokeAnimationView, StrokeOrderTile, CharacterTile, Manuscript, ToolPill, FuriganaText) | Xong, cần sửa theo review |
| B4 | Models, protocol repository, Mock repository đọc `MockData.json` (dời ngày theo `anchorDate`), `AppContainer`, `AppState`, `Router`, `Route`, `AppTab`, `MainTabView`, `RootView`, `ScreenFactory` + factory từng feature, `SpeechService`, `AppError`, `DebugLaunch` | Xong |
| B5–B8 | 12 màn + Credits đã code, chạy được trên Simulator | Xong bản đầu, cần sửa theo review |
| B9 | String Catalog, test ViewModel, rà kiến trúc → PR | Chưa làm |

Cách làm: 3 agent làm component song song, rồi 4 agent làm màn hình song song (B5/B6/B7/B8), rồi 3 agent review (kiến trúc + design system; đối chiếu thiết kế màn 0–5; màn 6–11).

## Đã sửa sau review (chưa chụp lại Simulator để kiểm)
- `FloatingTabBar` giãn hết màn hình → thêm `.fixedSize(vertical:)`.
- Tab bar cao hơn thiết kế → `MainTabView` đặt tab bar trong overlay bỏ qua safe area đáy (28pt tính từ mép màn hình).
- Bóng đổ in lên từng chữ con → `.shoShadow` thêm `.compositingGroup()`.
- `SessionRecord` → `SessionSummary` (hậu tố `Record` dành cho `@Model` SwiftData).
- Thêm token: `ShoBorder.hairline/emphasis`; text style `jpVertical`, `jpCaption`, `kanjiAnswer`, `uiButtonBold`, `uiCalloutBold` (cần bổ sung vào Figma).
- Xoá `PlaceholderScreen` (không còn dùng).

## Việc còn lại — sửa theo review (làm tiếp ngày mai)

### A. Component dùng chung (`Core/DesignSystem`)
1. **[major]** Mặt trời bị che: các thẻ nền Ai gọi `.background(bgBrand)` trước `.sunMotif` → đổi thứ tự (Journal CTA, JournalEntry card, Me profile). Nên làm `ShoCard(style: .brand, sun:)` dùng chung thay 5 bản tự dựng (PhraseOfTheDayCard, PhraseView, JournalView, JournalEntryView, SettingsView).
2. **[major]** `ShoToggleStyle` luôn vẽ label → toggle ở Me hiện nhãn 2 lần. Bỏ label khi `labelsHidden`/thêm tuỳ chọn chỉ có công tắc.
3. **[major]** `SelectableWord`: kanji bị xuống dòng (忙し/い) → `lineLimit(1)`, Klee SemiBold 22, thẻ cùng hàng cao bằng nhau.
4. **[major]** `BrandHeader`: nền Ai không tràn lên status bar (trong ScrollView `ignoresSafeArea` vô tác dụng) → mặt trời đè "5-day streak"; thiếu shippo trên nền Ai; chữ: eyebrow 13 Medium Kin, tiêu đề EN 16 Regular Mist, JP 40; mặt trời dùng `.sunMotif` thay `.offset`.
5. `StrokeOrderTile`: số thứ tự nét đè lên nét → đặt lệch vuông góc với hướng nét.
6. Touch target < 44pt: `ShoSegmentedControl` (36), `CharacterTile(compact:)` (34) → giữ hình, mở rộng vùng chạm.
7. `WordRow.dueLabel` nhận `String`/`Text` (tránh key rác `"%@"`).
8. `ShoButton`: cỡ small/medium bỏ shadow, chữ 12/14 theo thiết kế; thêm `isLoading`; cân nhắc size 52/58 (Done, Translate, Start writing).
9. Component mới nên có: `ErrorState`/`InlineError` (lặp 10 lần), `ShoLoadingView` (9 lần), `SectionHeader`, `FlowLayout` (gộp WrappingHStack + FuriganaFlowLayout), `VerticalText` (Today + Sign in), `ShoDivider`. Cân nhắc chuyển `RatingButton`, `CalendarDay` lên DesignSystem (có trong Figma).
10. Chuỗi UI cứng trong DesignSystem (ShoStepState, ShoProgressBar "Progress", RepetitionDots, SessionProgress, StrokeOrderTile, WritingPad, ManuscriptColumn, CharacterTile) → nhận label từ ngoài hoặc ghi ngoại lệ vào ARCHITECTURE.

### B. Theo màn
- **Sign in:** wordmark 26 Bold tracking 4%; 一日一字 dọc khoảng cách ~24pt, Mincho Medium (`jpVertical`); tagline 17 Regular; "CHOOSE YOUR LEVEL" 12 Regular Mist; pill đang chọn Bold; bỏ `.mincho(size: 15)`, opacity 0.92 literal.
- **Today:** [major] câu dọc 七転び八起き quá cao (41pt/chữ, thiết kế ~28) → dùng `jpVertical`, đẩy "Copy it out" + hàng Review khỏi màn; padding thẻ 20/22; "Learn & write" 14 Medium không shadow; nghĩa câu 16 Medium; nhãn loại câu trùng/không nhất quán với PhraseViewModel ("Proverb" vs "proverb") → một nguồn `Phrase.Kind` title; `Text("\(kind) · \(explanation)")` tạo key rác.
- **Word:** [major] mặt trời bị cắt dưới TopBar → `.scrollClipDisabled()` hoặc đặt ở nền màn; furigana từng chữ (data mock chưa có — cân nhắc thêm `furigana` theo ký tự vào schema); nút Listen 34pt; ô thứ tự nét dạng lưới 4 cột lấp đầy chiều ngang; `partOfSpeech` là chuỗi tiếng Anh → cần localize.
- **Writing:** dòng đọc thiếu romaji ("き · ki") → cần `RomajiConverter` trong `Logic/` + test hoặc thêm romaji vào data; tự viết lại `ShoStepState.states`; task tự chuyển (450ms) không huỷ khi vuốt back → huỷ trong `.onDisappear`.
- **Copy phrase:** [major] pad phải là `.trace` (hiện cả chữ mờ), không phải `.guided`; nghĩa nối bằng " — "; cột manuscript cao bằng pad; câu nhật ký dài dùng style nhỏ hơn + chừa chỗ mặt trời; cùng lỗi task không huỷ như Writing.
- **Review:** "How well did you remember it?" đặt ngay dưới thẻ; nút đáy cách đáy 36; bỏ `.kanji(size: 30)` → `kanjiAnswer`; RatingButton bỏ `.bold()` → `uiCalloutBold`; **nghiệp vụ:** không có thẻ đến hạn thì bước Review không bao giờ xong → phiên không hoàn thành (cần quyết định: tự đánh dấu xong khi không có thẻ).
- **Session complete:** nút "Back to Today" 16 Bold (`uiButtonBold`), nút viền 52pt; StatCard radius 20, padding 14/16, giá trị không tracking; `.tracking(2.4)` literal.
- **Notebook:** CalendarDay bỏ `.mincho(size: 12)` → `jpCaption`, bỏ `.bold()`, radius 10 literal; "Review now" 32pt không shadow; WordRow nghĩa 14.
- **Journal:** chip "N new words" 11 Regular; câu JP Mincho 17; seal 26pt.
- **New entry:** ô nhập 19 Regular; nút Translate 58pt Bold, "あ" Mincho 18; `sourceLanguage: "en"` cứng → lấy theo ngôn ngữ người dùng; task dịch không huỷ khi vuốt back.
- **Entry in Japanese:** [major] nút "Add N to review" bị bóp thành cột dọc (do `layoutPriority`) → tỉ lệ 1 : 1.4, `lineLimit(1)`; furigana màu washi (không phải kin); bỏ dấu 書 thừa cạnh Listen.
- **Me:** tên 17 Bold; "Sign out" 14.
- **Chung:** `Date.now` dùng trực tiếp ở Review/Notebook/SessionComplete/Settings VM → inject `now`; quy tắc "đủ nét = xong" lặp ở Writing + Phrase, độ chính xác giả 0.9 vs 0.92 → một hằng/helper chung (sau này là `StrokeMatcher`, C4); `sentenceCase` và ghép kana đọc lặp → `JournalEntry.reading`.

### C. B9
- String Catalog: hiện chỉ có 4 key (có cả chữ Nhật — sai §3.13). Build trong Xcode để đồng bộ key, xoá key rác/Nhật, thêm plural cho: "%lld words due", "%lld-day streak", "%lld characters · %lld strokes", "%lld entries", "%lld new words", "%lld selected", "Add %lld to review", "Tomorrow: %lld reviews and a new word", "Finish all %lld…", "You wrote all %lld characters by hand.", "%lld strokes written", "%lld min".
- Chưa có test target → tạo `ShoInkTests` (test ViewModel với mock).

### D. Câu hỏi cho chủ dự án
1. Spacing ngoài thang Figma xuất hiện nhiều (2, 6, 10, 14, 22, 28) và radius 24 → thêm vào Figma/token hay ép về thang hiện tại?
2. Hôm nay không có thẻ ôn đến hạn → coi bước Review là xong?
3. Thêm furigana theo từng ký tự + romaji vào schema data?

## Công cụ (trong `tools/dev/`)
- `typecheck.sh <paths…>` — typecheck một phần mã nguồn với đúng cài đặt của target (dùng khi nhiều agent cùng sửa).
- `shoot.sh [screen…]` — build sẵn rồi chụp màn hình từng màn qua tham số DEBUG `-ShoInkScreen <tên>` (xem `App/DebugLaunch.swift`). Cần build trước với `-derivedDataPath build/dd`.
- `gen_mock.py <out.json>` — sinh + kiểm tra `MockData.json`.

## Bắt đầu lại ngày mai
1. Chủ dự án xem bản hiện tại (chạy app hoặc `tools/dev/shoot.sh`), trả lời mục D.
2. Sửa mục A (component dùng chung) trước, rồi mục B theo từng nhóm màn (có thể song song B5/B6/B7/B8 vì tách file).
3. Build 0 warning → chụp lại 12 màn → review lại → chủ dự án duyệt → commit theo đợt (B0…B8) → B9.
