# MyDaru — project context

App iOS **học tiếng Nhật theo lộ trình** (Level → Unit → Lesson → Checkpoint) cho người đã biết kana, học từ + kanji qua **viết tay đúng thứ tự nét**, ôn SRS, sổ tay tự tạo, từ điển, Daily Reading và trợ lý AI. **Pivot 2026-12-09 — đặc tả gốc: `MyDaru/Docs/PIVOT_PLAN.md`** (thắng các docs cũ khi mâu thuẫn). Tên: **MyDaru** (đổi từ ShoInk ngày 2026-12-11, theo linh vật Daruma "Daru"). Luôn viết "MyDaru", không viết "Mydaru"/"My Daru". Tiền tố `Sho`/`.sho` trong Design System (ShoButton, Color.sho…) là di sản tên cũ, giữ nguyên.

## Cách làm việc (quan trọng) — vibe code (từ 2026-11-26)
- **Claude viết code**; chủ dự án là **product owner**: duyệt kế hoạch từng đợt, xem app trên Simulator, góp ý, chấp nhận.
- Làm theo **đợt** trong `MyDaru/Docs/ROADMAP.md` (B0…B9 cho Phase 1; C*, D*, E* cho Phase 2–4). Dòng "👉 Đợt tiếp theo" ở đầu file là việc hiện tại.
- Mỗi đợt: nói trước phạm vi → code đúng `MyDaru/Docs/architecture/ARCHITECTURE.md` + `MyDaru/Docs/DESIGN_SYSTEM.md` → **build sạch không warning**, chạy test → chạy Simulator, chụp màn hình so với `MyDaru/Docs/design/screens/*.dc.html` → báo cáo (ảnh, file thay đổi, phần chưa xong) → sửa theo góp ý → **hỏi Yes/No** rồi mới commit + push lên nhánh phase → tick ROADMAP, chuyển dòng 👉.
- **Git: theo `MyDaru/Docs/GIT_RULES.md`.** Mỗi phase **một nhánh** (cột "Nhánh" trong ROADMAP, hiện tại `feature/phase_1_frontend`); mọi đợt/task **commit thẳng lên nhánh phase**, **không tự tạo nhánh mới** (chốt 2026-12-06). Commit title 1 dòng tiếng Anh. **Không tự commit / push** (chốt 2026-12-07): xong task phải hỏi chủ dự án câu Yes/No ghi rõ nhánh + nội dung commit, Yes mới commit + push. **2 vai trò**: Developer làm code trên nhánh phase; BA chỉ sửa docs/spec/design trên nhánh `docs/update-<chủ-đề>`, **rebase lên nhánh phase trước mỗi lần commit/push**. Tạo nhánh mới, hoặc commit/push/merge/PR vào `main`, `develop`, `release/*`, `hotfix/*` → **phải hỏi chủ dự án**.
- Phase 1 dùng **dữ liệu giả (mock)** — một file `Resources/MockData/MockData.json` (schema ở `MyDaru/Docs/DATA_SCHEMA.md`); SwiftData + CloudKit ở Phase 2–3; BE + web admin + AI ở Phase 3 (Journal đã bỏ theo pivot).
- Build kiểm tra: `xcodebuild -project MyDaru.xcodeproj -scheme MyDaru -destination 'generic/platform=iOS Simulator' build CODE_SIGNING_ALLOWED=NO`.

## Quyết định đã chốt
- **Pivot (2026-12-09):** tab **Daily · Learn · AI · Dictionary · Notebook** (AI ở giữa), **Me = avatar góc trên phải**; **bỏ Journal** (AI thay thế); **không làm luyện đề JLPT**; luyện viết = bước trong lesson (Trace → Guided → nghe viết); test xếp lớp + ước tính level (chỉ khuyến nghị); sổ tay tự tạo + SRS; thị trường nước ngoài trước; freemium không quảng cáo; cần **BE + web admin** cho nội dung động (Daily Reading…) và AI. Linh vật **Daruma "Daru"** (chữ 勉) đã chốt 2026-12-10: dẫn đường + gương mặt tab AI (PIVOT_PLAN §11). Chi tiết `MyDaru/Docs/PIVOT_PLAN.md`. Các gạch đầu dòng dưới đây còn đúng trừ khi mâu thuẫn với pivot.
- Nền tảng: **iOS native, SwiftUI**. Xcode project `MyDaru.xcodeproj`, bundle `Daz.MyDaru`, deployment target iOS 26.2. Không dùng Core Data (đã gỡ template). App khoá giao diện sáng (`UIUserInterfaceStyle = Light`).
- Người dùng: **đã biết kana**, muốn học từ vựng nhanh + cách viết, phiên ~**15 phút/ngày**: Từ mới (3') → Luyện viết (5') → Chép câu (4') = phiên **3 bước** (con dấu khi đủ 3); Ôn tập SRS (~3') làm riêng trong Notebook, không thuộc phiên (chốt 2026-12-04).
- Thị trường **nước ngoài** → UI **tiếng Anh** trước; dùng String Catalog để thêm tiếng Việt sau.
- **Kiến trúc: MVVM + Repository** (chốt 2026-12-01).
- **Lưu trữ dữ liệu người dùng: CloudKit** (chốt 2026-12-01) — SwiftData đồng bộ vào CloudKit **private database** (`iCloud.Daz.MyDaru`); không tự dựng server lưu trữ. Nội dung học (từ, chữ, nét, câu) đóng gói trong app, không nằm trên CloudKit. Chi tiết: ARCHITECTURE.md §8.
- Đăng nhập: **Sign in with Apple** (dùng `SignInWithAppleButton` của hệ thống).
- Câu mỗi ngày: ことわざ + câu nói hay, câu ngắn 4–12 chữ.
- Nội dung **lõi** đóng gói sẵn trong app (offline): lộ trình N5, từ điển rút gọn, nét chữ. Nội dung động (Daily Reading, level mới) từ BE + cache. *(trước pivot: toàn bộ offline, không cần server)*

## Màn hình (12 + Onboarding) — spec ở `MyDaru/Docs/design/screens/`
Onboarding (6 màn toàn màn hình có Daruma dẫn đường, chỉ lần đầu, trước Sign in — `MyDaru/Docs/ONBOARDING_PLAN.md`) · 0 Sign in · 1 Daily (trước gọi Today) · 2 Word of the day · 3 Writing practice (Trace/Guided/Free) · 4 Copy the phrase · 5 Notebook · 6 Review (SRS Again/Hard/Good/Easy — màn push trong Notebook) · 7 Session complete · 8 Journal · 9 New entry (English) · 10 Entry in Japanese (furigana, chọn từ để ôn, chép tay) · 11 Me & settings · Learn (bộ từ → Flashcards + Quiz 4 đáp án, đợt B15 — `Docs/LEARN_PLAN.md`).
**Sẽ đổi theo pivot (đợt B16+):** tab bar **Daily · Learn · AI · Dictionary · Notebook** + avatar Me; bỏ màn 8–10 Journal. Hiện trạng code (2026-12-10): tab bar nổi **Daily · Learn · Daru (AI, nút Daruma nổi giữa) · Dictionary · Notebook**, avatar Me góc trên phải màn gốc → push Me trong stack tab đang mở; tab Daru + Dictionary đang là màn tạm "coming soon"; code Journal còn nhưng không còn đường vào (dọn ở B16). Trước đó: Daily · Learn · Notebook · Journal · Me (B13). Daily 毎日 = tổng quan hôm nay + nút Continue; Learn 学ぶ = học theo bộ từ: Flashcards + Quiz; Notebook = kho tra cứu/lưu trữ + **ôn tập (Review)**; Journal giữ nguyên; Me = JLPT, cài đặt, tài khoản. Chi tiết: `MyDaru/Docs/SCREEN_FLOWS.md` §0.

## Design system
Xem `MyDaru/Docs/DESIGN_SYSTEM.md` (màu, font, spacing, radius, shadow, component, icon → SF Symbols). Figma: https://www.figma.com/design/nZaxSau7UxvLVsJNVVXI73
- Gói Figma Starter/ghế View: chỉ ~20 lượt gọi Figma MCP mỗi tháng → hạn chế gọi Figma; ưu tiên đọc `MyDaru/Docs/DESIGN_SYSTEM.md` và file HTML trong repo.
- Màu chính: washi `#F5F1E8`, paper `#FFFDF8`, sumi `#1C1C1C`, ai `#1E2B45`, shu `#B23A30`, kin `#B08D57`, stone `#6B665E`.
- Font (OFL, phải bundle): Shippori Mincho, Klee One, Zen Kaku Gothic New.

## Nguồn dữ liệu (kiểm tra lại license trước khi phát hành)
- Nét chữ & thứ tự nét: **KanjiVG** (CC BY-SA 3.0, có cả kana) — nguồn chính; **AnimCJK** (bản Nhật, có median để chấm nét). Không dùng data nét chữ Trung (thứ tự nét khác).
- Từ vựng: **JMdict** qua `jmdict-simplified` (JSON), **KANJIDIC2**, `kanji-data` (cấp JLPT mới), Kanjium (pitch accent). Nghĩa tiếng Việt cho bản sau: dịch 1 lần + duyệt tay.
- Câu: Wiktionary (proverbs, 四字熟語), Tatoeba (CC BY 2.0 FR). Tự curate 365 câu.
- Phát âm: AVSpeechSynthesizer `ja-JP`, đọc theo **kana**; sau có thể pre-generate (VOICEVOX/Google TTS).
- Dịch nhật ký: LLM qua backend nhỏ (trả câu theo cấp JLPT + furigana + danh sách từ), dự phòng Apple Translation framework; tách từ/furigana bằng `CFStringTokenizer` hoặc MeCab.
- Data CC BY-SA cần màn "Credits & data licenses" trong app (đã có trong màn Me).

## Kiến trúc — BẮT BUỘC đọc `MyDaru/Docs/architecture/ARCHITECTURE.md` trước khi viết code
**MVVM + Repository** (không UseCase, không tách Domain/Data). Thư mục: `App/ · Core/{DesignSystem, Networking, Persistence, Services, Utilities} · Models/ · Repositories/ · Logic/ · Features/ · Resources/`.
Rule tóm tắt:
- View chỉ dựng UI từ `Core/DesignSystem` + state của ViewModel; không gọi Repository/API/SwiftData.
- ViewModel `@Observable @MainActor`, nhận dependency qua init (protocol), không biết màu/font, không dùng DTO/`@Model`.
- Repository = protocol + `Default…` impl + endpoint `private` trong cùng file; trả struct trong `Models/`; không gọi repository khác.
- API RESTful qua `Core/Networking/APIClient` (URLSession async/await), lỗi map về `AppError`.
- Thuật toán thuần (chấm nét, SRS, chọn từ của ngày) trong `Logic/`, bắt buộc có test.
- Không hard-code màu/font/spacing ngoài `Core/DesignSystem/Tokens`; component dùng ở ≥2 feature → chuyển vào DesignSystem, đặt tên theo Figma.
- Chỉ `AppContainer` được khởi tạo repository/service thật.
- **Đa ngôn ngữ** (hiện chỉ `en`, sau thêm vi và các ngôn ngữ khác): mọi chuỗi UI qua `Resources/Localization/Localizable.xcstrings` (plural, comment, `FormatStyle` cho ngày/số); nội dung học (nghĩa, giải thích) lưu theo mã ngôn ngữ trong BundledData với fallback `en`; chữ Nhật không bao giờ vào String Catalog. Chi tiết: ARCHITECTURE.md §3.13.

## Kỹ thuật cốt lõi
- Ô viết: SwiftUI `Canvas` + `DragGesture` tự thu điểm từng nét (không dùng PencilKit). Chấm nét: resample ~32 điểm, so điểm đầu/cuối/hướng + DTW với path KanjiVG; ngưỡng theo cài đặt Gentle/Standard/Strict.
- Render nét mẫu: parse path SVG của KanjiVG → `Path`, animate `trim(from:to:)`.
- Lưu trữ: SwiftData + CloudKit private database; tiến độ SRS (SM-2/FSRS).

## Tài liệu trong repo
- `MyDaru/Docs/PLAN.md` — kế hoạch đầy đủ, lộ trình, rủi ro.
- `MyDaru/Docs/architecture/ARCHITECTURE.md` — kiến trúc, cấu trúc thư mục, rule từng phần, quy ước đặt tên, checklist.
- `MyDaru/Docs/DESIGN_SYSTEM.md` — token & component.
- `MyDaru/Docs/design/screens/` — HTML từng màn (+ `canvas.json`).
- `MyDaru/Docs/brand/logo/` — logo SVG/PNG. **Logo chính = bản nền sáng** (Paper, nét bút Ai, mặt trời Shu); bản nền Ai là `*-dark-*`. App icon: Any = sáng, Dark = tối (đã gắn vào `Assets.xcassets/AppIcon.appiconset`).

## Bước tiếp theo
Xem dòng "👉 Đợt tiếp theo" trong `MyDaru/Docs/ROADMAP.md`.
