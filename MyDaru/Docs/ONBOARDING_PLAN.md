# MyDaru — Kế hoạch màn Onboarding

> **Cập nhật 2026-12-10 — bản Daruma (đã chốt, đã code, thắng các mục bên dưới khi mâu thuẫn).** Design: `design/screens/OnboardingDaruma.html`.
> 6 màn, mỗi màn 1 Daruma "Daru" + bong bóng thoại; bố cục giữ nguyên (cảnh minh hoạ 300×300 → tiêu đề → mô tả → chấm trang → nút):
>
> | # | Step | Daruma | Nội dung |
> |---|---|---|---|
> | 1 | `welcome` | happy · はじめまして！ | Mặt trời Shu mọc, Daruma nảy lên (nối mạch splash), câu dọc 一歩ずつ |
> | 2 | `path` | determined · がんばろう！ | Thẻ N5 · Unit 1, đường chấm qua bài 一 二 三 (Up next) → checkpoint 関 |
> | 3 | `writing` | normal · 書いてみよう！ | Ô viết 木 (ngón tay đi theo nét) + Trace · Guided · From memory |
> | 4 | `notebook` | reading | Thẻ 勉強 từ Daily Reading → hàng sổ tay (Daily words ✓) → Again/Hard/**Good**/Easy |
> | 5 | `ai` | excited (avatar) | Chat có furigana + nút "Call Daru" nhãn Premium |
> | 6 | `goal` | front, gật khi đổi mục tiêu | Mục tiêu ngày 5/10/15/20 phút (lưu `dailySessionMinutes`) + **Find my level · 5 min** (ghi cờ `placementTestRequested` trong `AppPreferencesRepository` — test xếp lớp làm sau, PIVOT_PLAN §3.3) / **Start from N5 Unit 1** |
>
> **Sign in** đồng bộ theo: kamon 書 thay bằng Daruma (happy) trước mặt trời Shu + bong bóng "ようこそ！ / Save your progress.", tagline "Learn Japanese step by step, and write every word by hand.", chữ dọc 一歩ずつ; giữ wordmark, nút Sign in with Apple, ghi chú iCloud (`Login.dc.html` là bản cũ).
>
> Bỏ chọn cấp JLPT ở onboarding (pivot: cấp do test xếp lớp khuyến nghị). Code: `Features/Onboarding/Scenes/Onboarding*Scene.swift`, Daruma dùng chung `Core/DesignSystem/Components/Mascot/DarumaView.swift`.
>
> Phần dưới là bản 5 màn cũ (2026-12-04), giữ để tra cứu.

Ngày: 2026-12-04 · Trạng thái: **đã code + commit (B14, `657c4bf`), chờ duyệt** — §7 #2–#5 làm theo đề xuất; #6 chưa làm. **Đã chốt thứ tự (2026-12-04): Splash → (lần đầu) Onboarding → Sign in → app** — giới thiệu trước để níu chân người dùng, rồi mới xin đăng nhập. Không vẽ spec HTML (làm thẳng code).

## 1. Hiện trạng
- `Features/Onboarding/` thực chất chỉ có **Sign in** (`SignInView` + `SignInViewModel`): kamon 書, tagline, chọn cấp JLPT, Sign in with Apple.
- Luồng mở app: Splash (Lottie) → `AppState.phase` = `.signedOut` → Sign in / `.signedIn` → MainTabView.
- Không có màn nào giới thiệu app làm gì, phiên học ra sao, viết theo thứ tự nét thế nào.

## 2. Mục tiêu
Người mới mở app lần đầu hiểu trong **≤ 40 giây**:
1. MyDaru là gì (mỗi ngày một từ, một câu, viết tay).
2. Phiên 3 bước mỗi ngày → được con dấu.
3. Viết theo thứ tự nét trên ô viết.
4. Ôn tập trong Notebook, nhật ký Journal.
Onboarding hiện **trước Sign in**, chỉ lần đầu mở app trên máy; xong (hoặc Skip) → Sign in.

## 3. Bố cục — màn toàn màn hình (chốt 2026-12-04: trước Sign in nên là **screen**, không phải dialog)

```
┌──────────────────────────────┐
│                       Skip   │  ← bỏ qua → nhảy tới màn cuối (chọn cấp); ẩn ở màn cuối
│                              │
│      CẢNH ANIMATION          │  ← khung thiết kế 300×300, tự thu nhỏ trên máy nhỏ
│                              │
│      Title (UI/Title)        │
│   Mô tả 1–2 dòng (UI/Body)   │
│   [N5 N4 N3 N2 N1]  (màn 5)  │
│                              │
│          ● ━ ○ ○ ○           │  ← chấm trang
│  [        Next  →         ]  │  ← màn cuối: "Get started"
└──────────────────────────────┘
```

- Nền Washi + shippo (`shoScreenBackground`). Cả cảnh + chữ trượt theo trang (`TabView` page), chấm + nút cố định ở đáy.
- **Chuyển màn:** bấm **Next** hoặc **vuốt ngang**; haptic `.selection`.
- Cảnh chỉ chạy khi màn đang hiện (`isActive`), chạy lại khi quay lại; **Reduce Motion** → hình tĩnh trạng thái cuối.

## 4. Các bước (đề xuất 5)

| # | Hộp thoại | Animation trên sân khấu | Tái dùng |
|---|---|---|---|
| 1 | **Welcome to MyDaru** — "One word. One phrase. Written by hand, every day." | Mặt trời Shu mọc lên, nét bút vẽ chữ 日 theo thứ tự nét (bundle chưa có nét 書), con dấu 書 đóng xuống. | `StrokeAnimationView`, `HankoSeal` |
| 2 | **15 minutes a day** — "Learn a new word, write it, copy a phrase. Finish all three to earn today's seal." | 3 thẻ nhỏ (New word → Write → Copy) lần lượt sáng lên, thanh 3 bước chạy đầy, con dấu 完 đóng xuống. | `SessionProgress`, `HankoSeal` (animatesIn) |
| 3 | **Write in the right order** — "Follow each stroke. MyDaru checks the order and direction." | Ô viết: chấm tay đi theo nét số 1→n của một chữ (vd. 木), nét mực hiện theo đầu ngón; nét sau hiện số thứ tự. | `WritingGuides`, `InkBrush`, `StrokeOrderTile` |
| 4 | **Review what you've saved** — "Words you keep come back in Notebook right when you're about to forget them." | Thẻ từ lật mặt (kanji → nghĩa), 4 nút Again/Hard/Good/Easy, Good sáng lên, thẻ trượt vào chồng. | `RatingButton`, `WordRow` |
| 5 | **Your day, in Japanese** — "Write a few lines in English. Get them back in Japanese, then copy them by hand." + **chọn cấp JLPT** ngay trong hộp thoại | Câu tiếng Anh gõ ra từng chữ → mờ đi, câu Nhật có furigana hiện ra → con dấu 書. | `FuriganaText`, `HankoSeal`, `LevelPill` |

Sau bước 5: **Get started** → màn Sign in (chỉ còn nút Sign in with Apple, vì cấp đã chọn ở bước 5).

## 5. Luồng & kiến trúc

```mermaid
flowchart LR
    Splash --> R{"đã xem onboarding<br/>trên máy này?"}
    R -- "chưa (lần đầu)" --> OB["Onboarding (5 bước)"] --> SI["Sign in"]
    R -- "rồi, chưa đăng nhập" --> SI
    R -- "rồi, đã đăng nhập" --> Main["MainTabView"]
    SI --> Main
```

- `AppState.Phase`: `.launching → .onboarding → .signedOut → .signedIn`. `restore` xét cờ đã xem trước, rồi tới phiên đăng nhập; `finishOnboarding()` → `.signedOut` (Sign in). Đăng xuất → về Sign in, **không** hiện lại onboarding.
- Cờ "đã xem onboarding" là **theo máy** (lúc này chưa có tài khoản) → repository mới `AppPreferencesRepository` (protocol + `Default…` lưu `UserDefaults` + `Mock…`), chỉ `AppContainer` khởi tạo. Cấp JLPT chọn ở bước 5 lưu tạm ở đây; đăng nhập xong `SignInViewModel` đọc ra và ghi vào `SettingsRepository` (ViewModel gọi 2 repository, repository không gọi nhau — đúng rule).
- `Features/Onboarding/`:
  - `OnboardingView` (sân khấu + hộp thoại + pager), `OnboardingViewModel` (`@Observable @MainActor`: `steps`, `index`, `next()`, `back()`, `skip()`, `finish()`, `selectedLevel`).
  - `Scenes/` — mỗi cảnh một view nhỏ (`WelcomeScene`, `SessionScene`, `StrokeScene`, `ReviewScene`, `JournalScene`), nhận `isActive` để chạy/dừng animation.
  - `SignInView` giữ trong thư mục, bỏ phần chọn cấp (chuyển sang bước 5 onboarding).
- Pager: `TabView(.page(indexDisplayMode: .never))` cho phần vuốt + chấm trang tự vẽ (đúng token), hoặc `ScrollView` + `.scrollTargetBehavior(.paging)`. Đề xuất `ScrollView` paging: điều khiển được animation sân khấu và tránh lỗi chỉ báo trang mặc định.
- Animation: **SwiftUI thuần** (`trim`, `Canvas`, `PhaseAnimator`/`KeyframeAnimator`, `TimelineView`) — tái dùng component sẵn có, nhẹ, tôn trọng Reduce Motion, không cần designer làm file. Lottie (đã có cho splash) chỉ dùng nếu muốn minh hoạ dạng tranh vẽ.
- Chuỗi UI vào String Catalog; DebugLaunch thêm `onboarding` + `onboarding=<bước>` để mở nhanh.
- Test: `OnboardingViewModel` (next/back/skip/finish ghi cờ, chọn cấp), `AppState.restore` chọn đúng phase.
- Me › Settings: thêm hàng "Show introduction again" (tuỳ chọn).

## 6. Các đợt (B14)
| Đợt | Việc | Kết quả để duyệt |
|---|---|---|
| **B14a** Spec | Vẽ `Docs/design/screens/Onboarding.dc.html`: 5 bước tĩnh + ghi chú animation từng cảnh (theo quy trình MOTION_PLAN: spec trước, code sau). | File HTML |
| **B14b** Khung | `AppState.onboarding`, `AppPreferencesRepository`, `OnboardingView/ViewModel`, pager vuốt + Next/Skip/chấm trang, hộp thoại, cảnh tạm (ảnh tĩnh); Sign in bỏ chọn cấp; test. | Chạy được luồng đầy đủ |
| **B14c** Cảnh 1–3 | Animation Welcome, Session, Stroke. | Xem trên máy |
| **B14d** Cảnh 4–5 | Animation Review, Journal + chọn cấp; Reduce Motion cho cả 5. | Xem trên máy, chốt |

## 7. Cần chủ dự án chốt
1. ~~Thứ tự~~ — **đã chốt:** Splash → lần đầu Onboarding → Sign in → app.
2. **Số bước:** 5 như §4, hay gọn 3 (Welcome · Daily + viết · Review + Journal)?
3. **Chọn cấp JLPT** chuyển vào bước cuối onboarding (đề xuất) hay giữ ở Sign in?
4. **Nền sân khấu:** Washi sáng (đề xuất, hộp thoại Paper nổi lên) hay Ai tối như Sign in hiện tại?
5. **Animation:** SwiftUI thuần (đề xuất) hay Lottie (cần làm file minh hoạ)?
6. Có cho xem lại từ Me › Settings không?
