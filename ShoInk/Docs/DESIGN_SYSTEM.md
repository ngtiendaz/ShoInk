# ShoInk Design System

Nguồn chính: **Figma** https://www.figma.com/design/nZaxSau7UxvLVsJNVVXI73 (3 trang: Foundations · Assets · Components).
Bản HTML tham chiếu từng màn: `docs/design/screens/*.dc.html` (đọc như spec; mở bằng trình duyệt sẽ thiếu runtime `support.js`).
Canvas thiết kế gốc (claude.ai artifact): https://claude.ai/artifact/9yan59bGZ5hAvcSU6dt1kw

Phong cách: Washi (giấy) + Ai 藍 (chàm, thương hiệu) + Shu 朱 (đỏ son, nhấn) + Kin 金 (vàng đồng). Hoạ tiết **shippo 七宝** mờ trên nền, mô-típ **mặt trời đỏ** lấp ló góc, mọi nút **bo capsule**, nhiều khoảng trắng. UI tiếng Anh (thêm tiếng Việt sau qua String Catalog).

## Màu

Tên token SwiftUI gợi ý: `Color.sho.<camelCase>` (đã đặt sẵn trong code syntax iOS của biến Figma).

### Primitives
| Token | Hex | Dùng cho |
|---|---|---|
| washi | `#F5F1E8` | Nền app |
| paper | `#FFFDF8` | Thẻ, ô viết, thanh |
| paperWarm | `#F8F4EC` | Ô thứ tự nét |
| sumi | `#1C1C1C` | Chữ, nét mực, nút primary |
| inkSoft | `#4F4A43` | Segment chưa chọn |
| stone | `#6B665E` | Chữ phụ |
| muted | `#8C8579` | Disabled / chữ lớn mờ (không dùng cho chữ nhỏ — tương phản thấp) |
| ai | `#1E2B45` | Thương hiệu: header, trạng thái chọn |
| aiTint | `#E7EAF1` | Chip cấp độ, ghi chú |
| aiSoft | `#8E98B0` | Nhóm "Learning" trên thanh chồng Notebook (2026-12-11) |
| mist | `#C9CCD6` | Chữ phụ trên nền Ai |
| shu | `#B23A30` | Nhấn: con dấu, nút Next, gợi ý nét |
| shuDeep | `#8E2C24` | Chữ đỏ trên nền tint, destructive |
| shuLight | `#D9604E` | Con dấu trên nền Ai |
| shuTint | `#F3E3DF` | Chip thành công, ô icon |
| sunTint | `#EFD9D3` | Mặt trời trên nền sáng |
| kin | `#B08D57` | Nhãn vàng trên Ai, furigana trên Ai |
| line | `#E8E1D3` | Viền thẻ, đường kẻ ô |
| lineStrong | `#DDD5C6` | Viền chip, chấm chưa xong |
| divider | `#EDE7DB` | Đường chia dòng, nét mờ |
| track | `#EFE9DD` | Nền segmented control |

### Semantic (alias về primitives)
- `bg/` app=washi · surface=paper · surfaceWarm=paperWarm · brand=ai · accent=shu · inverse=sumi · track · brandTint=aiTint · accentTint=shuTint · sunTint · inactive=lineStrong · gold=kin (huy hiệu ✓ bài xong ở lộ trình Learn, 2026-12-11)
- `text/` primary=sumi · secondary=stone · muted · soft=inkSoft · onBrand=washi · onBrandSecondary=mist · gold=kin · brand=ai · accent=shu · accentDeep=shuDeep · onAccent=paper · watermark=lineStrong (chữ Nhật mờ góc ô)
- `border/` default=line · subtle=lineStrong · divider · strong=sumi · brand=ai · gold=kin · accent=shu · onBrand=washi
- `icon/` primary=sumi · secondary=stone · onBrand=washi · accent=shu
- `data/` known=ai · learning=aiSoft · tricky=shu · savedOnly=lineStrong (mức nhớ của từ — Notebook, 2026-12-11)
- `motif/` sun=shu · sunOnBrand=shuLight · patternLight=ai (7%) · patternDark=washi (7%)

## Typography
3 font Google (SIL OFL — phải đóng gói vào app): **Shippori Mincho** (tiêu đề/câu Nhật), **Klee One** (chữ mẫu viết tay), **Zen Kaku Gothic New** (UI; thêm bản **Black** chỉ cho số lớn Number/Display — 2026-12-10).

| Style | Font | Size/Line | Tracking |
|---|---|---|---|
| JP/Display | Shippori Mincho ExtraBold | 42/48 | +6% |
| JP/Title | Shippori Mincho ExtraBold | 20/26 | 0 |
| JP/Phrase | Shippori Mincho Bold | 26/32 | +12% |
| JP/Sentence | Shippori Mincho Medium | 18/30 | 0 |
| Kanji/Hero | Klee One SemiBold | 62/68 | 0 |
| Kanji/Card | Klee One SemiBold | 50/58 | 0 |
| Kanji/Card Compact | Klee One SemiBold | 40/46 | 0 |
| Kanji/Tile | Klee One Regular | 28/34 | 0 |
| Kanji/List | Klee One Regular | 22/28 | 0 |
| Kana/Reading | Klee One Regular | 14/20 | +30% |
| UI/Title | Zen Kaku Gothic New Bold | 28/34 | 0 |
| UI/Headline | Zen Kaku Gothic New Bold | 22/28 | 0 |
| UI/Body Large | Zen Kaku Gothic New Medium | 18/26 | 0 |
| UI/Body | Zen Kaku Gothic New Regular | 15/22 | 0 |
| UI/Body Strong | Zen Kaku Gothic New Medium | 15/22 | 0 |
| UI/Button | Zen Kaku Gothic New Medium | 16/20 | 0 |
| UI/Callout | Zen Kaku Gothic New Regular | 13/19 | 0 |
| UI/Caption | Zen Kaku Gothic New Regular | 12/16 | 0 |
| UI/Overline | Zen Kaku Gothic New Medium | 11/14 | +14%, UPPERCASE |
| UI/Label Bold | Zen Kaku Gothic New Bold | 11/14 | 0 |
| UI/Tab | Zen Kaku Gothic New Regular | 11/14 | 0 |
| UI/Furigana | Zen Kaku Gothic New Regular | 10/12 | +2% |

**Style bổ sung trong code — cần thêm vào Figma** (`ShoTextStyle.supplementary`):

| Style | Font | Size/Line | Tracking | Dùng ở |
|---|---|---|---|---|
| JP/Screen Title (`jpScreenTitle`) | Shippori Mincho ExtraBold | 40/46 | +6% | Tiêu đề màn tab nền Washi (手帳, 日記) |
| JP/Vertical (`jpVertical`) | Shippori Mincho Bold | 24/24 | 0 | Câu dọc Today (bước ~28/chữ qua `VerticalText`) |
| JP/Vertical Caption (`jpVerticalCaption`) | Shippori Mincho Medium | 15/15 | 0 | 一日一字 Sign in |
| JP/Caption (`jpCaption`) | Shippori Mincho Medium | 12/14 | 0 | Ngày trên lịch con dấu |
| Kanji/Answer (`kanjiAnswer`) | Klee One SemiBold | 30/36 | 0 | Đáp án thẻ ôn |
| UI/Eyebrow (`uiEyebrow`) | Zen Kaku Gothic New Medium | 13/19 | +8% | Ngày trên header Today (màu Kin) |
| UI/Subtitle (`uiSubtitle`) | Zen Kaku Gothic New Regular | 16/22 | 0 | Tên EN cạnh tiêu đề Nhật ("Today", "Journal") |
| UI/Button Bold (`uiButtonBold`) | Zen Kaku Gothic New Bold | 16/20 | 0 | Nút / tiêu đề nhấn mạnh |
| UI/Callout Bold (`uiCalloutBold`) | Zen Kaku Gothic New Bold | 13/19 | 0 | Segment đang chọn, nút đánh giá |
| UI/Button Medium (`uiButtonMedium`) | Zen Kaku Gothic New Medium | 14/20 | 0 | Nút cỡ Medium |
| UI/Button Small (`uiButtonSmall`) | Zen Kaku Gothic New Medium | 12/16 | 0 | Nút cỡ Small / Extra Small |
| UI/Caption Bold (`uiCaptionBold`) | Zen Kaku Gothic New Bold | 12/16 | 0 | Ngày hôm nay trên lịch |
| UI/Body Small (`uiBodySmall`) | Zen Kaku Gothic New Regular | 14/20 | 0 | Nghĩa trong Word Row |
| UI/Wordmark (`uiWordmark`) | Zen Kaku Gothic New Bold | 26/32 | +4% | "ShoInk" ở Sign in |
| UI/Tagline (`uiTagline`) | Zen Kaku Gothic New Regular | 17/27 | 0 | Khẩu hiệu Sign in |
| UI/Overline Small (`uiOverlineSmall`) | Zen Kaku Gothic New Regular | 12/16 | +14%, UPPERCASE | "CHOOSE YOUR LEVEL" (Sign in) |
| UI/Caption Wide (`uiCaptionWide`) | Zen Kaku Gothic New Regular | 12/16 | +20% | "お疲れさまでした" (Session complete) |
| UI/Body Medium (`uiBodyMedium`) | Zen Kaku Gothic New Medium | 16/22 | 0 | Nghĩa câu trên thẻ phrase (Today) |
| UI/Headline Bold (`uiHeadlineBold`) | Zen Kaku Gothic New Bold | 17/22 | 0 | Tên người dùng (Me) |
| UI/Body Bold (`uiBodyBold`) | Zen Kaku Gothic New Bold | 15/22 | 0 | Level Pill đang chọn, nút "Copy by hand" |
| JP/Sentence Small (`jpSentenceSmall`) | Shippori Mincho Medium | 17/26 | 0 | Câu Nhật trên Journal Card |
| UI/Input (`uiInput`) | Zen Kaku Gothic New Regular | 19/30 | 0 | Chữ gõ trong Text Area (New entry) |

## Spacing · Radius · Size
- **Spacing** (`Spacing.*`): xxxs 2* · xxs 4 · xsPlus 6* · xs 8 · smMinus 10* · sm 12 · mdMinus 14* · md 16 · lg 18 · xl 20 · xlPlus 22* · xxl 24 · xxlPlus 28* · xxxl 36 · top 54. Lề màn hình 20, padding thẻ 20–22, khoảng giữa các thẻ 12, nút dưới cách đáy 36.
- **Radius** (`Radius.*`): xs 8 · xsPlus 10* · sm 12 · md 18 · mdPlus 20* · lg 22 (thẻ mặc định) · lgPlus 24* (thẻ nền Ai) · xl 26 · pad 28 (ô viết, flashcard) · full 999 (mọi nút/chip).
- `*` = token bổ sung theo quyết định 2026-12-03 (giá trị thiết kế dùng lặp lại) — **cần thêm vào Figma** (Foundations › Spacing / Radius). Feature không viết số literal cho spacing/radius/cỡ chữ.
- **Size** (`ShoSize.*`): icon 16/20/24 · touch tối thiểu 44 · nút: `buttonExtraSmall` 32* · `buttonSmall` 36 · `buttonMedium` 40 · `buttonLargeCompact` 52* · `buttonLarge` 56 · `buttonExtraLarge` 58* · `buttonXL` 64 · tab bar 62. (`*` cần thêm vào Figma.)

## Elevation (drop shadow, spread 0)
| Style | Màu | Opacity | Y | Blur |
|---|---|---|---|---|
| Raised (thẻ) | ai | 7% | 10 | 28 |
| Floating (ô viết, flashcard) | ai | 9% | 14 | 34 |
| Tab bar / tool pill | ai | 8% | 8 | 24 |
| Button Primary | sumi | 18% | 10 | 24 |
| Button Accent | shu | 30% | 10 | 24 |
| Button Brand | ai | 22% | 10 | 22 |
| Segment thumb | sumi | 12% | 1 | 3 |
| Mascot (Daruma, 2026-12-10) | shuDeep | 18% | 10 | 28 |

## Hoạ tiết & mô-típ
- **Shippo**: tile 32×32, 5 vòng tròn r=16 (4 góc + tâm), nét 0.8, màu Ai 7% trên Washi / Washi 7% trên Ai. Trong code: xuất tile @3x và lặp (`Image(...).resizable(resizingMode: .tile)`) hoặc vẽ bằng `Canvas`.
- **Mặt trời**: hình tròn Shu (trên Ai) hoặc Sun tint (trên Washi), đặt lệch ra ngoài góc header/thẻ.
- **Con dấu hanko**: viền 1.5 (lớn: 3), bo ~22%, xoay −8°, chữ Shippori Mincho ExtraBold. Trang trí — ẩn khỏi VoiceOver.

## Icon
Line icon 24, nét 1.8, đầu bo tròn (Figma: trang Assets, 19 icon). Trong code dùng **SF Symbols** weight regular tương đương: arrow.right, chevron.left/right, xmark, checkmark, plus, bookmark, speaker.wave.1, pencil, arrow.uturn.backward, play, trash, lightbulb, info.circle, magnifyingglass (search, thêm 2026-12-04), rectangle.on.rectangle.angled (flashcards) và checklist (quiz) — thêm 2026-12-06 cho tab Learn; tab: smallcircle.filled.circle (Daily — trước là Today), square.stack (Learn), book.closed (Notebook), pencil (Journal), person (Me); arrow.counterclockwise (Review) không còn là tab (cấu trúc tab mới 2026-12-04, `SCREEN_FLOWS.md` §0).

## Components (Figma → SwiftUI)
- **Cơ bản**: Button (Primary/Accent/Secondary × L56/M40/S36), Button On Brand (On Brand/Outline On Brand), Icon Button (Surface 44 · Ghost 48 · Accent 64 · Brand 34), Chip (Level/Status/Success/Prompt/Prompt Selected/Tag), Segment + Segmented Control, Level Pill, Tab Item + Tab Bar (nổi, cách 2 bên 20, cách đáy 28, cao 68; icon 26 trên nhãn 11; tab chọn = viên Ai 52×32 ôm icon + nhãn Ai Medium — 2026-12-04), Toggle, Hanko Seal (Shu/On Brand/On Sun × XS/S/M/L), Session Progress (3 bước: New word · Write · Copy — từ 2026-12-04), Progress Bar, Repetition Dots, Rating Button (Again/Hard/Good/Easy), Calendar Day.
- **Mới trong code (2026-12-03) — cần thêm vào Figma**:
  - **Brand Card** (`ShoBrandCard` / modifier `.shoBrandSurface`): nền Ai → shippo (tuỳ chọn) → mặt trời Shu → nội dung, cắt theo bo góc. Mặt trời dựng sẵn: `.topCorner` 110/−30 (Phrase), `.topCornerSmall` 100/−30 (Me), `.topCornerLarge` 120/−36 (Journal entry), `.bottomCorner` 110/−26,−40 (Journal CTA). Padding: `.brandCard` 18/20, `.brandCardLarge` 20/22 (Today), `.brandCardCompact` 16/18 (Me), `.brandCardEntry` 18/20/16. Radius mặc định 24.
  - **Section Header** (`SectionHeader`): UI/Overline Stone (Mist trên Ai) + phụ kiện phải, thụt 4.
  - **Divider** (`ShoDivider`): 1pt, Divider / Line / Washi 14% trên Ai; ngang hoặc dọc.
  - **Vertical Text** (`VerticalText`): chữ dọc 縦書き, ô vuông theo cỡ chữ + khoảng cách; dấu câu đổi dạng dọc, ー xoay.
  - **Flow Layout** (`FlowLayout`): `Layout` xếp hàng tự xuống dòng (chip, ô furigana).
  - **Error State** (`ErrorState`) + **Inline Error** (`InlineError`): thông điệp + nút thử lại; Inline nền Shu tint chữ Shu deep.
  - **Loading** (`ShoLoadingView`): spinner Stone (Mist trên Ai) + nhãn tuỳ chọn.
- **Tham số / biến thể mới (2026-12-03, đợt 2) — cần thêm vào Figma**:
  - **Hanko Seal** thêm size `.extraSmall`: cạnh 26, chữ 12, viền 1.5 (Journal Card "Copied by hand").
  - **Level Pill** đang chọn dùng UI/Body Bold (15 Bold).
  - **Text Area** (`ShoTextArea`) thêm `textStyle` (mặc định UI/Body Large; New entry dùng UI/Input 19/30).
  - **Stat Card** bo góc & padding theo style: `.onBrand` (Done) bo 20 (`Radius.mdPlus`), padding 14/16; `.surface`/`.brand` (Notebook) bo 18 (`Radius.md`), padding 12/14.
  - **Word Row**: nghĩa dùng UI/Body Small (14 Regular).
  - **Manuscript Column**: `ManuscriptColumn.dividerHeight` (1) + `ManuscriptColumn.height(forCount:cellSize:)` để caller căn cột theo ô viết.
  - **Chip** (`ShoChip`) thêm `textStyle` để thay chữ mặc định của variant (Journal "4 new words" = Level + UI/Tab 11 Regular).
  - **Button** cao theo `ShoSize`: Extra Large 58 · Large 56 · Large Compact 52 · Medium 40 · Small 36 · Extra Small 32.
- **Mới / đổi (2026-12-04, B10–B11) — cần thêm vào Figma**:
  - **Search Field** (`ShoSearchField`): viên thuốc cao 44, nền Paper, viền Line (Ai khi đang gõ), kính lúp 16 Stone bên trái, nút xoá ⓧ khi có chữ; chữ UI/Body. Icon mới `search` = `magnifyingglass`.
  - **Stat Card** bấm được (`action`, `isSelected`): Notebook dùng 3 thẻ làm bộ chọn mục — thẻ đang chọn `.brand` (nền Ai), còn lại `.surface`; haptic `.selection`.
  - **Example Sentence** (`ExampleSentenceText`) chuyển vào DesignSystem (dùng ở Word + màn chi tiết từ).
  - **Bottom Sheet** (`.shoBottomSheet`, `Core/DesignSystem/Components/Overlays`): tự dựng thay sheet hệ thống (iOS 26 cho sheet độ cao vừa nổi, hở mép) — tấm Washi dính sát đáy & 2 bên, bo 2 góc trên 28 (`Radius.pad`), shadow Raised, grabber 36×5, nền mờ Sumi 30% (chạm để đóng), kéo grabber xuống > 80 để đóng, cao 62% màn, tôn trọng Reduce Motion; màn gọi ẩn tab bar khi mở. Hiện **không còn màn nào dùng** (chi tiết từ chuyển sang toàn màn hình 2026-12-06).
  - **Chi tiết từ** (`Features/WordDetail`, dùng chung) — **toàn màn hình** (`fullScreenCover` ở `MainTabView`, mở bằng `Router.showWord` khi chạm từ ở Notebook, Learn › Deck, Quiz › Missed words; 2026-12-06): không kéo xuống để đóng, chỉ đóng bằng nút ✕ (Icon Button) góc trên phải; một ScrollView duy nhất, nền Washi + shippo. Thẻ đầu: trái = chip loại từ · cấp (+ chip learning/known), romaji UI/Caption, nghĩa UI/Body Large, nút tròn Surface 44 (Listen, Save); phải = chữ Nhật có furigana (Kanji/Card 50, từ > 3 chữ dùng Kanji/Answer 30). Dưới: Characters (Character Tile, lưới 4 cột), Example (thẻ phẳng), đáy: Button Primary L "Learn to write".
  - **Me** có tiêu đề `BrandHeader("私", "Me", .plain)` + mặt trời Sun tint như Journal.
  - ~~**Seal Calendar Card**~~ — bỏ khỏi Daily 2026-12-06 (logic `Logic/SealCalendar` + component Calendar Day giữ lại để dùng sau).
  - **Streak Badge** (Daily, 2026-12-06): trong header Ai, cùng dòng "Daily session · N min": chỉ `flame.fill` + số ngày, UI/Caption. Hôm nay đủ 3 bước → lửa Shu light + số Washi; chưa → cả hai Mist (xám).
  - **Word of the Day Card / Phrase of the Day Card** — thẻ mù (2026-12-06), qua `BlindCard`: mặt sau (`BlindCardBack`) Paper / Ai + shippo + khung Kin mảnh lùi 8 + bố cục ngang: con dấu 字 / 句 cỡ medium bên trái, overline + "Tap to reveal" bên phải (ngang để mặt sau không cao hơn mặt trước, tránh đè thẻ dưới); chạm → lật 3D quanh trục Y (spring 0.6), cao luôn theo mặt trước. Mặt trước gọn, chevron góc dưới phải, không nút. Word: padding 18, chữ Kanji/Card Compact 40/46 (> 4 ký tự → Kanji/Answer 30, tối đa 2 dòng), cách đọc ≤ 2 dòng, nghĩa ≤ 3 dòng. Phrase: padding Brand Card 18/20, câu dọc chia đều cột (ưu tiên ≤ 4 chữ/cột, tối đa 3 cột), con dấu 句/完 cỡ extraSmall nằm trong hàng overline (không đè chữ), nghĩa ≤ 4 dòng, giải thích ≤ 3 dòng.
  - **Recent Deck Row** (Daily › Recent): thẻ phẳng padding 14 — tên Nhật JP/Title + tên Anh + chip cấp, thanh tiến độ + "N / M known", chevron.
  - **Streak Celebration** (màn trước Session complete): nền Ai, mặt trời Shu 200 thở nhẹ, lửa Washi 88 phóng lên (spring), số Kanji/Hero đếm lên, 7 ô ngày 34 (con dấu = Shu light + lửa), "Streak kept!" UI/Title. Reduce Motion: hiện thẳng trạng thái cuối.
- **Brand Header** (cập nhật 2026-12-04: mặt trời `.brand` đổi thành 150, lòi phải 50, đỉnh cao hơn safe area 18 — cùng vị trí với mặt trời Sun tint của Notebook / Journal / Me; 2026-12-06: streak quay lại header dạng Streak Badge, bỏ thẻ lịch con dấu) (cập nhật 2026-12-03): nền Ai + shippo Washi 7% tự kéo lên dưới status bar (cả trong ScrollView), eyebrow UI/Eyebrow Kin, JP/Display, EN UI/Subtitle Mist, mặt trời 132 neo cạnh hàng tiêu đề (không đè hàng "streak"). Kiểu `.plain` dùng JP/Screen Title 40.
- **Ghép sẵn**: Top Bar, Brand Header, Word Card, Phrase Card (chữ dọc), Journal Card, Info Note, Stat Card, List Row, Word Row, Settings Row, Selectable Word, Character Tile, Stroke Order Tile, Writing Pad (田字格: kẻ ô, nét mờ, mực, gợi ý nét kế), Manuscript Cell (原稿用紙), Tool Pill, Text Area, Kamon Emblem.

- **Splash** (2026-12-04): nền `bgSplash` trắng tinh `#FFFFFF` (cùng màu launch screen hệ thống để không chớp), logo động Lottie `Resources/Animations/ShoInkSplash.json` cỡ 240pt giữa màn: nét bút Ai quét (0,13–1s) → mặt trời Shu hiện + phóng nhẹ (0,83–1,37s), tổng 2s; giữ 0,25s rồi mờ dần 0,3s sang Today / Sign in. Reduce Motion: khung cuối tĩnh.

- **InkLoader** (2026-12-04, vẽ lại theo góp ý): vòng ensō 円相 **một nét bút lông đi từ mảnh tới đậm** — đặt bút nhẹ ở góc dưới trái (150°), đầu nét mảnh 20% và tách 4 sợi xơ mực (kasure), quét theo chiều kim đồng hồ 330° dày dần (tối đa 13% đường kính, nhấp nhô nhẹ), dừng bằng đầu bút tròn đậm trước điểm đầu một khe; đường tâm lệch ±2,5% như vẽ tay. Chuyển động: nét được viết ra theo hướng bút (mặt nạ trim đường tâm, đường cong ink 0,9 s) → giữ → mờ 0,3 s → lặp 1,6 s, chạy bằng `keyframeAnimator`; hình nét tính sẵn một lần và vẽ thành một lớp (`drawingGroup`) để không giật. 72 pt toàn màn, 28 pt khi kéo để tải lại; màu Ai (`textBrand`), trên nền Ai dùng Mist; Reduce Motion → 3 chấm. `ShoLoadingView` dùng InkLoader, chỉ hiện khi tải > 300 ms.
- **Mực của Writing Pad** (2026-12-04, sửa theo góp ý): nét bút lông `InkBrush`, đường đi làm mượt Catmull-Rom, mỗi điểm lưu kèm thời gian. Bề dày theo **tốc độ tay thật** (cạnh ô/giây, làm mượt theo thời gian 0,07 s): chậm 110% → nhanh 72% của 4,8% cạnh ô. **Đặt bút** = vệt bút xiên 45° (khởi bút, bầu dục nghiêng), không phải chấm tròn. **Giữ bút một chỗ quá 0,15 s → mực loang theo thân nét**: đoạn nét quanh chỗ giữ phình thoai thoải (ease-out) tới 135% bề dày sau ~1,35 s, lan ~3 bề dày dọc nét mỗi phía — không vẽ hình tròn riêng; loang ngay khi đang giữ, nhấc bút giữ nguyên. **Nhấc bút**: vuốt nhanh rồi thả → đuôi dài tới 14% cạnh ô, mảnh dần tới mũi nhọn 6% (hane/harai); dừng rồi nhấc → đuôi ngắn, đầu tròn (tome). Nét đang viết và nét đã xong vẽ cùng công thức, không quầng/không lớp loang chồng lên sau khi nhấc → không nhấp nháy.
- **Kéo để tải lại** `.shoRefreshable(tone:action:)` (2026-12-04): xem MOTION_PLAN §4.2.
- **ScreenSun** (2026-12-04): mặt trời góc phải trên của các tab (Today Shu, Journal / Notebook / Me Sun tint) — 150, lòi phải 50, đỉnh = safe area − 18 nhưng không cao hơn 44 tính từ đỉnh màn (máy tai thỏ không sát pin). ScrollView gốc gắn `.readsScreenSafeArea()`, nội dung gắn `.screenSun(_:)`.

- **Daruma — linh vật "Daru"** (2026-12-10, `Core/DesignSystem/Components/Mascot/DarumaView.swift`, design `Docs/design/screens/OnboardingDaruma.html`) — cần thêm vào Figma:
  - `DarumaView(_ mood:, height:)`: ảnh 3D trong `Assets.xcassets/Daruma/daruma-<mood>` (gốc ở `Docs/brand/mascot/poses/`), bóng **Mascot**, ẩn VoiceOver. 10 biểu cảm `DarumaMood`: front (mặc định) · normal (gợi ý) · happy (chào, xong bài) · determined (bắt đầu, test, lộ trình) · excited (điểm cao, AI) · surprised (lên cấp) · confused (không có kết quả, sai) · sad (mất streak, điểm thấp) · reading (đang tải, sổ trống) · sleeping (chưa học hôm nay, offline). Chữ trên bụng: 勉.
  - `DarumaSpeechBubble(_ japanese:, english:, tail:)`: bong bóng Paper viền Line bo 18, đuôi 8 (`.bottomLeading` / `.bottomTrailing` / `.leading`), câu Nhật **JP/Speech** (Mincho Bold 16/22, style mới) + dòng dịch UI/Caption Stone, bóng Raised.
  - Quy tắc: mỗi màn tối đa 1 Daruma, ≤ ~40% chiều cao vùng minh hoạ; chỉ ở khoảnh khắc cảm xúc (onboarding, streak, kết quả lesson, quiz feedback, trạng thái trống/lỗi/tải) và tab AI; không đặt trên chữ đọc / ô viết / thẻ từ; Me / cài đặt / Credits không dùng. Màu thân đỏ tươi hơn Shu — giữ trong ảnh, UI vẫn dùng Shu. Reduce Motion → đứng yên.
  - Icon mới `call` = `phone` (gọi thoại với Daru).
- **Tab bar mới** (2026-12-10, pivot): Daily · Learn · **Daru** · Dictionary · Notebook. `FloatingTabBarItem(tab:title:mascot:)` = nút tròn Ai 56 có Daruma (front) cao 40 nằm trọn trong vòng, viền Paper 3 (đang chọn: viền Shu + phóng 1.06), bóng Button Brand, đáy trùng đáy ô icon nên nhô ~24 lên trên thanh; nhãn cùng hàng tab khác. Viền thanh vẽ ở nền để nút nổi không bị cắt. Icon mới `tabDictionary` = `text.magnifyingglass` (tra cứu — khác hẳn quyển sổ của Notebook).
- **Avatar Button** (`AvatarButton`): tròn 40 Paper, viền Line, icon person 20, bóng Raised, vùng chạm 44 — góc trên phải màn gốc (cùng lúc hiện với tab bar) → Me.
- **Daruma Sleeping** (`DarumaSleepingView`, Lottie `Resources/Animations/DarumaSleeping.json` 240×180, 30fps, 3s lặp): Daruma `sleeping` (đã xoá chữ z có sẵn trong ảnh, **thêm lông mày** lấy từ Daru thức, dáng thả lỏng theo mắt nhắm) đứng yên, 3 chữ "z" nét Ai bay chéo lên phải, to dần 55→110%, hiện/mờ, cách nhau 1s. Reduce Motion → khung 40. Sinh từ ảnh bằng script (vẽ z bằng path, không dùng font).
- **Daruma Awake** (`DarumaAwakeView`, Lottie `Resources/Animations/DarumaAwake.json` 240×180 — cùng khung, cỡ, vị trí với Daruma Sleeping, 30fps, 4s lặp): tách từ ảnh `determined` + sách + sao thành lớp thân / lông mày / lòng đen (cắt theo lòng trắng bằng track matte) / sao. Thân đứng yên; mắt liếc trái → phải → lên (±3pt); lông mày nhướng 3pt + nghiêng ±3° theo ánh nhìn; sao nhấp nhô 7pt + phóng 96–112% (không lắc theo thân). Reduce Motion → khung 0.
- **Daily (phương án C, `design/screens/DailyDaruma.html`, chốt 2026-12-10)**: header `.plain` Washi "毎日 Daily" + eyebrow ngày.
  - **Daruma Greeting**: Daru Lottie 160×120 (ngủ khi chưa giữ chuỗi / thức khi đã giữ) trước mặt trời Sun tint 112, bong bóng `DarumaSpeechBubble(wraps: true)` đuôi trái — câu Nhật theo giờ (おはよう／こんにちは／こんばんは, やった！ khi đã giữ) + một dòng việc nên làm. Mỗi lần màn / tab Daily hiện ra: khung bong bóng **bật ra** từ phía Daru (scale 0.6→1 + mờ, spring 0.38/0.62, sau 150ms), chờ 320ms rồi lời nói **gõ từng chữ** (Nhật 60ms/chữ, Anh 18ms/chữ); khung đã đủ cỡ (`DarumaSpeechBubble(typedCount:)` — ký tự chưa gõ trong suốt). Reduce Motion → hiện hết.
  - **Streak Week Card** (padding 12): lửa 34 (Shu / Stone) bên trái + số ngày Number/Display bên phải, "day streak" UI/Caption sát dưới (spacing −6), khối căn giữa, đệm ngang 8; phải = tuần lịch S M T W T F S (luôn bắt đầu Chủ nhật), 7 ô tròn 26: ngày đã xong = tròn Shu chữ 完 Paper, hôm nay viền gạch Shu 1.5, ngày khác viền Strong 1.
  - **Continue Deck Card**: ô chữ Nhật 52 nền Ai tint + overline "Continue · N5 · x / y known" + tên bộ + `ShoProgressBar`, nút tròn Shu ▶ 44.
  - **Stat Tile** (`StatTile`, trước là Daily Tile — chuyển vào DesignSystem 2026-12-11 vì Notebook dùng chung): 2 ô/hàng, phần trên cao 44 + 2 dòng chú thích 1 dòng, cắt "…"; tuỳ chọn `marker` (chấm vuông 8 bo 2 trước caption), `glyph` (chữ Nhật JP/Caption heavy màu watermark góc trên phải), `action` (không có → chỉ hiển thị). Daily: số từ cần ôn (Number/Display Shu) · từ của ngày (JP/Title).
  - **Daily Reading Card** (mục "Daily reading", cuộn ngang tràn mép, thẻ rộng 260): ô chữ đại diện 64 nền Sun tint chữ Shu deep JP/Title, chip cấp, tiêu đề JP/Sentence small, "My breakfast · 6 sentences" UI/Caption. TẠM 3 bài mock (`MockReadingRepository`), chưa có màn đọc.
  - Icon `streak` = `flame`.
- **Mascot Empty State** (`MascotEmptyState`): bong bóng thoại + Daruma 150 + tiêu đề UI/Headline + mô tả UI/Body, căn giữa — tab tạm, danh sách trống, không có kết quả.

## Logo
"Fude & Hi 筆と日": một nét bút lông (có hất *hane*) dưới mặt trời đỏ. Không có chữ.
- **Logo chính (chốt 2026-11-16): bản nền sáng** — nền Paper `#FFFDF8`, nét bút Ai `#1E2B45`, mặt trời Shu `#B23A30`; bản bo góc có viền Line `#E8E1D3` 0.5%. File: `shoink-logo.svg`, `shoink-logo-rounded.svg`, `shoink-app-icon-1024.png` (vuông, không alpha — App Store), `shoink-logo-rounded-1024/512.png`.
- **Bản tối** (nền Ai + shippo mờ, nét Washi): `shoink-*-dark-*`. Dùng làm app icon ở Dark Mode.
- Cả hai đã gắn vào `Assets.xcassets/AppIcon.appiconset` (Any = sáng, Dark = tối). Tất cả nằm trong `docs/brand/logo/`.
- Figma component `Logo` vẫn có 3 kiểu (App Icon tối, On Light, Mono); "On Light" là logo chính.

### Notebook (dashboard, `design/screens/NotebookDashboard.html`, phương án B chốt 2026-12-11 — thay kiểu D)
- Thứ tự: header `.plain` "手帳 Notebook" (không eyebrow) → **thẻ tổng quan** → **hàng 4 ô mức nhớ** → kệ "My notebooks" → **By topic** → **By JLPT level**. Bỏ grid words/characters/phrases, danh sách All words, ô "to review" (ôn tập mở từ Daily), Phrases, Characters. Chủ đề + JLPT nằm ở Notebook vì Learn chuyển sang lộ trình (Chương → Bài).
- **Thẻ tổng quan**: `ShoCard` padding 16 — tổng số từ Number/Display + "words" UI/Caption Stone, phải "+N this week" (thẻ thêm trong 7 ngày, ẩn khi 0); dưới là **Stacked Bar**.
- **Stacked Bar** (`ShoStackedBar`): capsule cao 8 nền Track, các đoạn cách nhau 2, đoạn 0 bị bỏ; màu `data/`; ẩn VoiceOver.
- **Mastery Count Tile** (`Features/Notebook/Components/MasteryCountTile`): 4 ô một hàng, khoảng cách 8, cao tối thiểu 66, bo 18, padding 10, Paper viền Line + bóng Raised — số UI/Headline (Tricky > 0 → Shu) + chấm vuông 8 màu `data/` + nhãn UI/Caption (Known · Learning · Tricky · Saved). **Chỉ để xem.** Phân nhóm: `Logic/WordMastery` — Known = khoảng ôn ≥ 21 ngày; Tricky = chưa thuộc và `lapses` ≥ 3; còn lại Learning; Saved = từ trong sổ chưa có thẻ ôn (TẠM luôn 0 — sổ chưa lưu danh sách từ).
- **Topic Card** (mục "By topic", cuộn ngang tràn mép như Daily reading, khoảng cách 12): thẻ rộng 240 padding 12 — ô chữ đầu vuông 72 (= chiều cao cột chữ, thanh tiến độ thẳng cạnh dưới ô) nền Sun tint chữ Shu deep JP/Title, tên Nhật JP/Sentence small, tên Anh UI/Caption, "N words · x / y known" UI/Caption Muted, `ShoProgressBar`. Chạm → màn bộ từ (push trong stack Notebook). Nguồn: Learn decks (mock 4 bộ); "known" theo `WordMastery`. Nhãn mục có "See all ›" → màn **All topics** (`Route.topics`): TopBar back + "語彙 By topic", danh sách dọc TopicCard giãn hết chiều ngang (`fillsWidth`), khoảng cách 12.
- **Level Card** (mục "By JLPT level", **danh sách dọc cố định** N5 → N1, khoảng cách 8 — không cuộn ngang): thẻ ngang giãn hết chiều ngang, bo 22, padding 12 — trái ô mã cấp 52 bo 12 (JP/Title Ai trên Ai tint), phải "x / y known" UI/Caption + `ShoProgressBar` (đã thuộc / số từ của cấp trong kho từ). Cấp đang học (cấp thấp nhất còn từ chưa thuộc, `WordMasteryRules.learningLevel`): nền Ai, ô mã cấp Washi 12% chữ Washi, chữ phụ Mist, thanh `.onBrand` (Kin). Cấp khó hơn cấp đang học: ổ khoá `lock.fill` 16 Muted bên phải, mã cấp Muted. Chỉ để xem.
- **Leather Notebook Cover** (124×156 ~4:5): màu da `leatherIndigo/Ochre/Moss/Charcoal` + vân `leather-grain` (texture xám tile, nhân `multiply`), sáng góc trên trái / tối góc dưới phải, gáy tối nhẹ, chỉ may gạch 3/2 Paper 24% cách mép 5, mép giấy lộ phải 3pt; dây chun 7pt màu `…Strap` cách mép phải 16; đai giấy Paper cao 40 cách đáy 22: 4 vạch 3×18 (strap · Shu · da · Ai) + tên **UI/Cover Label** (Gothic Bold 10) + tên Nhật **JP/Cover Label** (Mincho 9, chỉ khi người dùng đặt), dài thì "…"; bỏ logo 書 (2026-12-10). Bóng `.floating`. Tham số `scale` (lưới 1.3, sheet 1.2).
- **Notebook Shelf Item**: bìa + dưới bìa tên sổ UI/Body strong + "48 words" UI/Caption, rộng bằng bìa, 1 dòng "…".
- **New Notebook Tile**: cùng cỡ bìa, viền gạch 5/4 `borderStrong` 1.5, nút + tròn 36.
- Kệ "My notebooks": cuộn ngang tràn mép màn, khoảng cách 16, `.scrollClipDisabled()` để bóng không bị cắt. TẠM 4 sổ mock (`MockUserNotebookRepository`), chưa mở / tạo sổ.
- Kệ có "See all ›" (UI/Callout bold, Ai) bên phải nhãn → **My notebooks** (`design/screens/NotebookAll.html`): TopBar back + "手帳 My notebooks", dòng "N notebooks · N words", lưới 2 cột bìa 1.3× (khoảng cách 18 / 22), FAB tròn Shu 60 `.buttonAccent` góc phải dưới. Ô "New notebook" trên kệ → My notebooks mở sẵn sheet.
- **Sheet "New notebook"**: sheet hệ thống `.large` (bàn phím tự đẩy), nền Washi, bo 28; Cancel + tiêu đề JP/Title; xem trước bìa 1.2× trên mặt trời Sun tint 180; ô nhập Paper cao 50 bo 18 (chỉ Name, bắt buộc ≤ 40 ký tự — bỏ tên Nhật); bàn phím đè lên nút Create (`.ignoresSafeArea(.keyboard)`), chạm ra ngoài ẩn bàn phím; 4 ô màu tròn 44, chọn = vòng Sumi 2 + ✓; nút "Create notebook" primary full width, mờ khi tên trống. TẠM lưu trong bộ nhớ (mock actor), tắt app là mất.

### Learn (lộ trình chương → bài, `design/screens/LearnPath.html`, chốt A + C 2026-12-11 — thay danh sách bộ từ)
- Thứ tự: header `.plain` "学ぶ Learn" → hàng cấp: `ShoChip(.level)` "N5 · Beginner" (chưa chạm được) + "x / y lessons" UI/Caption Stone → mỗi chương: **Chapter Card** + **Lesson Path**. Mỗi lần màn hiện (mở tab, quay về) → đặt bài kế vào giữa màn, không cần cuộn tìm. Cuộn tới mức bài kế ra khỏi màn (< 50% nút còn thấy) → hiện **FAB quay về** góc phải dưới ngay trên tab bar: tròn Shu 56 màu phẳng (không viền, không bóng), mũi tên chevron Paper 24 chỉ về phía bài kế (tâm nút ở trên tâm màn → `up`, ở dưới → `down`), hiện/ẩn bằng phóng + mờ; chạm → cuộn mượt về, **tâm nút** bài kế ở đúng giữa **màn hình** — căn bằng đo đạc: lấy toạ độ màn của tâm nút trừ tâm màn, cuộn thêm đúng độ lệch (`ScrollPosition.scrollTo(y:)`), đo lại và chỉnh tới khi lệch < 1pt; sát đầu / cuối nội dung thì dừng ở mép. Ẩn khi sheet mở. Luật mở bài: `Logic/LessonPath` — bài kế = bài đầu tiên chưa xong theo thứ tự chương → bài, các bài sau khoá. MVP chỉ N5.
- **Chapter Card** (`Features/Learn/Components/ChapterCard`): bo 22, padding 16 × 14. Đang học: nền Ai + bóng Floating, overline "Chapter 1 · N5" UI/Overline Kin, tên Anh UI/Headline Bold Washi + tên Nhật JP/Caption Mist, "4 / 7 done" · "Lesson 4 next" UI/Caption Mist, `ShoProgressBar(.onBrand)`, chữ Nhật đầu tên chương JP/Display Washi 7% ở góc phải dưới. Xong: Paper viền Line + ✓ tròn Ai 28. Chưa mở: Paper viền Line + ổ khoá tròn Track 28, "N lessons" · "Finish chapter N to unlock" Muted.
- **Lesson Path** (`LessonPathView` + `LessonTrail`): nút xếp uốn lượn giữa → phải → giữa → trái (x = 50% · 74% · 50% · 26% bề ngang), cách nhau 104; đường chấm nét 4, dash [1, 11], đầu tròn — rời nút từ cạnh bên (phía nút kế) rồi cong xuống vào đỉnh nút kế, nên không cắt nhãn; bóng chú thích Paper che đoạn vào bài kế — đoạn đã đi `border/brand` 40%, đoạn sau `border/subtle`. Bài kế: chừa thêm 64 phía trên cho **bóng chú thích** (Paper bo 18, đuôi nhọn, bóng Raised: "Start · Lesson 4" UI/Callout Bold + "6 steps · about 8 min" UI/Caption Stone) và **Daru** `.determined` cao 64 phía đối diện (Daru duy nhất trên màn). Chạm nút / bóng → sheet.
- **Lesson Node** (`LessonNode`): bài thường tròn 56 — xong = Ai, chữ số Nhật JP/Title Washi, huy hiệu ✓ 22 nền `bg/gold`; **bài kế** = Shu 66 chữ JP/Phrase, quầng Shu tint 9; không đổ bóng (màu phẳng); khoá = Track viền Line strong 1.5 chữ Muted. Checkpoint 関 (bo 12) / Chapter test 試 (62, bo 18): Paper viền Kin 1.5 chữ Kin; khoá = Track + huy hiệu ổ khoá 22 nền Paper. Nhãn tên bài UI/Caption Stone (bài kế UI/Caption Bold Shu deep) nền trong suốt.
- **Lesson Sheet** (`LessonSheet`, trong `shoBottomSheet(heightFraction: nil)` — cao vừa nội dung, không cuộn, ẩn tab bar; mở = trượt lên bằng lò xo; đóng (✕, nền mờ, kéo) = trượt xuống bằng offset từ đúng chỗ đang đứng, nền mờ nhạt theo vị trí tấm, tab bar trượt vào cùng lúc; kéo xuống ở bất kỳ đâu trên tấm): nút ✕ (Icon Button Surface) góc trên phải ngang hàng khối tiêu đề, overline "Chapter 1 · Lesson 4" Kin, tên bài UI/Headline + tên Nhật JP/Sentence small Stone, chip các từ mới (`ShoChip(.level)`, `FlowLayout`), `ShoCard` các bước (ô chữ Nhật 32 nền Ai tint 札 文 筆 問 聞 話 + tên bước UI/Body Strong + chi tiết UI/Caption Muted: "5 words", điểm ngữ pháp, kanji cần viết), đáy: bài kế = Button Accent L "Start lesson · about 8 min"; bài xong = Button Secondary L "Review lesson"; bài khoá = Info Note (icon khoá). TẠM: chưa có màn Lesson → "Start" mở Flashcards của bộ từ gắn với bài (push trong stack Learn).
