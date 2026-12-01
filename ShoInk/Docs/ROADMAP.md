# ShoInk — Roadmap (vibe code theo đợt)

Claude viết code, chủ dự án duyệt. Mỗi đợt: **phạm vi → code → build sạch + test → Simulator + ảnh so với design → góp ý → chấp nhận → commit → tick**.

| Phase | Nội dung | Nhánh | Trạng thái |
|---|---|---|---|
| **1. Frontend** | Design system, khung app, 12 màn, dữ liệu giả | `feature/phase-1-frontend` | 🔵 Đang làm |
| **2. Data & Logic** | Data đóng gói thật, nét KanjiVG, chấm nét, SRS, SwiftData | `feature/phase-2-data` | ⚪ |
| **3. Backend & tích hợp** | Sign in with Apple, CloudKit, serverless dịch nhật ký | `feature/phase-3-backend` | ⚪ |
| **4. Hoàn thiện & phát hành** | Tiếng Việt, accessibility, tối ưu, App Store | `feature/phase-4-release` | ⚪ |

> **👉 Đợt tiếp theo:** `B0` — Dọn dẹp

---

## Phase 1 — Frontend (dữ liệu giả)

Đã có trước khi chuyển sang vibe code: 3 font + `FontRegistrar`, `Color+Sho` (primitive + semantic), cấu trúc thư mục, String Catalog rỗng.

- [ ] **B0 · Dọn dẹp** — xoá `Persistence.swift` + `Fonts.swift` rỗng, commit icon sáng `AppIcon-1024.png`, thêm `.swift-format`, khoá giao diện sáng, sửa log lỗi font.
- [ ] **B1 · Tokens** — `Font+Sho` (21 kiểu, Preview tự có font), `Spacing`, `Radius`, `Shadow`, `DesignSystemGallery`.
- [ ] **B2 · Components 1** — `ShoIcon`, `ShoButton` (+ On Brand), `ShoIconButton`, `ShoChip`, `ShoCard`, `TopBar`.
- [ ] **B3 · Components 2** — Segmented, Toggle, LevelPill, ProgressBar, RepetitionDots, SessionProgress, HankoSeal, ShippoBackground, SunMotif, FloatingTabBar.
- [ ] **B4 · Khung app + mock** — `AppTab`, `Route`, `Router`, `MainTabView`, `AppContainer`, `RootView`; Models; protocol repository + mock; `PreviewData`.
- [ ] **B5 · Màn 1** — Sign in, Today, Word of the day (+ `SpeechService` đọc thật).
- [ ] **B6 · Màn 2** — Writing (ô vẽ tay, Trace/Guided/Free, tool pill), Copy the phrase.
- [ ] **B7 · Màn 3** — Review, Session complete, Notebook.
- [ ] **B8 · Màn 4** — Journal list, New entry (dịch giả lập), Entry in Japanese (furigana), Me & settings.
- [ ] **B9 · Hoàn thiện** — điều hướng đủ 12 màn, chuỗi UI vào String Catalog, test ViewModel, rà kiến trúc → PR vào `develop`.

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
