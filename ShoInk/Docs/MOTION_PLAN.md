# ShoInk — Kế hoạch Motion, Popup & Dialog 

Ngày: 2026-12-03 · Trạng thái: **đã chốt hướng**, đang vẽ spec HTML (`docs/design/screens/Motion*.dc.html`), chưa code.

## Quyết định đã chốt (2026-12-03)
- Mức sống động: **vừa phải** — mỗi màn tối đa 1 điểm nhấn, không hạt/hoa bay, không confetti.
- Dialog: **dùng của hệ thống** — `.alert` (xác nhận 2 nút) và `.confirmationDialog` (hành động phá huỷ / nhiều lựa chọn). Không tự dựng `ShoDialog`.
- Quy trình: **vẽ spec HTML trong `docs/design/screens/` trước**, duyệt xong mới code.
- **Không làm splash / animation logo mở app** — đã có màn splash.

## 0. Hiện trạng (đã có trong code)
- Nhấn nút co nhẹ (`ShoPressableButtonStyle`), tab bar trượt chọn bằng `matchedGeometryEffect`, Segmented/Toggle `snappy` + haptic `.selection`.
- `ShoProgressBar`, `SessionProgress`, `RepetitionDots` animate theo giá trị, đã tôn trọng **Reduce Motion**.
- `HankoSeal` có hiệu ứng đóng dấu; `StrokeAnimationView` vẽ nét tuần tự.
- Review: lật đáp án fade + nút rating trượt lên. Writing: badge phản hồi fade.
- Loading chỉ là `ProgressView` (`ShoLoadingView`, nút `isLoading`); **chưa có** dialog, toast, sheet, skeleton, pull-to-refresh, hiệu ứng vào màn.
- Thời lượng đang rải rác trong `Metrics` từng file (0.2, 0.25, `revealDuration`…), chưa có token chung.

## 1. Nguyên tắc chuyển động — "mực thấm giấy"
Phong cách: **tĩnh, có chủ đích, như mực loang trên washi** — mức **vừa phải**. Không nảy lố, không confetti, không hạt bay.
1. **Ít mà chất**: mỗi màn tối đa 1 chuyển động "điểm nhấn"; còn lại chỉ là fade/slide ngắn.
2. **Mực & giấy**: hiệu ứng mượn ngôn ngữ thư pháp — nét bút được vẽ ra (`trim`), mực loang (scale + blur → nét), con dấu đóng (scale 1.3 → 1, xoay −8°).
3. **Nhanh**: tương tác 120–200 ms; chuyển trạng thái 250–350 ms; ăn mừng ≤ 1.2 s và **có thể chạm để bỏ qua**.
4. **Reduce Motion bắt buộc**: mọi animation có nhánh thay thế (cross-fade 0.2 s, hoặc tắt hẳn). Không dùng parallax/shimmer khi bật.
5. **Haptic đi kèm có nghĩa**: `.selection` (chọn), `.success` (đúng nét, xong phiên), `.warning` (sai nét), `.impact(.soft)` (đóng dấu). Không haptic khi cuộn.
6. **Không chặn người dùng**: loading > 300 ms mới hiện indicator (tránh nháy); skeleton thay spinner cho nội dung có hình dạng biết trước.

## 2. Token mới — `Core/DesignSystem/Tokens/Motion.swift`
| Token | Giá trị | Dùng cho |
|---|---|---|
| `Motion.Duration.instant` | 0.12 | nhấn nút, chọn chip |
| `.quick` | 0.2 | fade badge, toast ra/vào |
| `.standard` | 0.3 | đổi state màn, lật thẻ |
| `.slow` | 0.5 | vào màn (stagger), dialog |
| `.ceremony` | 1.0 | đóng dấu, hoàn thành phiên |
| `Motion.Curve.ink` | `.timingCurve(0.2, 0.8, 0.2, 1)` | mực loang, ra nhanh vào chậm |
| `Motion.Curve.settle` | `.spring(duration: 0.4, bounce: 0.15)` | sheet, dialog, thẻ |
| `Motion.Curve.snap` | `.snappy(duration: 0.25)` | thumb, tab |
| `Motion.stagger` | 0.05 / phần tử, tối đa 6 | danh sách vào màn |

Kèm helper: `View.shoAnimation(_:value:)` tự chuyển về cross-fade khi Reduce Motion; `Haptics` enum mỏng bọc `sensoryFeedback`. Gom các `Metrics.*Duration` hiện có về token này.

## 3. Component mới (vào DesignSystem, thêm Gallery + Figma sau)

### 3.1 Loading
| Component | Mô tả | Thay cho |
|---|---|---|
| **`InkLoader`** | Nét bút lông 一 (hoặc vòng ensō 円相) tự vẽ bằng `trim` lặp lại, màu Ai; nhãn tuỳ chọn. Reduce Motion → 3 chấm mờ dần. | `ShoLoadingView` toàn màn |
| **`ShoSkeleton`** / `.shoPlaceholder(when:)` | Khối bo góc màu Line, hiệu ứng "giấy thấm" — dải sáng Paper quét chéo 1.4 s. Reduce Motion → nhấp nháy opacity tĩnh. | Lần tải đầu Today, Notebook, Journal, Word |
| **Nút loading** | Giữ spinner hiện tại, thêm cross-fade nhãn ↔ spinner. | — |
| **`TranslatingView`** | Cho dịch nhật ký (1–5 s): câu tiếng Anh mờ dần, chữ Nhật "hiện ra" từng ký tự kiểu viết tay, kèm dòng phụ đổi lần lượt ("Choosing words for N4…", "Adding furigana…"). | `isTranslating` trên nút |

### 3.2 Popup / Dialog / Sheet / Toast
| Component | Hình thức | Animation |
|---|---|---|
| **Alert hệ thống** | `.alert(_:isPresented:presenting:)` — tiêu đề + mô tả + 2 nút (`.cancel` + `.destructive` khi phá huỷ). Chỉ đặt `.tint(Color.sho.ai)` cho đồng bộ. | Của hệ thống. |
| **Confirmation dialog hệ thống** | `.confirmationDialog` — action sheet từ dưới lên cho xoá / nhiều lựa chọn. | Của hệ thống. |
| **`ShoSheet`** | Bottom sheet Paper (dùng `.sheet` hệ thống + `presentationDetents`, `presentationBackground(Color.paper)`, grabber). | Mặc định hệ thống. |
| **`ShoToast`** | Viên thuốc nổi trên tab bar: icon + 1 dòng + nút "Undo" tuỳ chọn; tự ẩn 2.5 s; vuốt xuống để tắt. Kiểu: success (nền Ai, icon ✓ Kin), info (nền Paper, chữ Sumi), error (nền Shu tint, chữ Shu deep) — chưa có màu xanh "success" riêng, nếu cần thì thêm token sau. Quản lý qua `ToastCenter` trong environment. | Trượt lên + fade (`settle`), haptic theo kiểu. |
| **`CelebrationOverlay`** | Lớp phủ toàn màn cho khoảnh khắc lớn (xem §4.3). | Kịch bản riêng, chạm để bỏ qua. |

> Dialog dùng **của hệ thống** (chốt 2026-12-03): VoiceOver, Dynamic Type, Liquid Glass có sẵn; không cần component riêng. Chỉ thêm modifier tiện ích `.shoConfirm(_ confirmation: Binding<Confirmation?>)` nếu ≥2 feature lặp code.

## 4. Dùng ở đâu

### 4.1 Dialog & sheet cần thêm
| Màn | Khi nào | Loại | Nội dung |
|---|---|---|---|
| Me | Bấm Sign out | `.alert` (destructive) | "Sign out? Your progress stays in iCloud." · Sign out / Cancel |
| Me | Đổi cấp JLPT, giờ nhắc học, độ chấm nét | `ShoSheet` (medium) | Picker; lưu → toast "Saved" |
| Writing / Phrase / Review | Bấm ✕ giữa phiên | `.alert` | "Leave today's session? You'll keep what you've done." · Keep going / Leave |
| Journal New | Thoát khi có chữ chưa dịch | `.confirmationDialog` | "Discard this entry?" · Discard / Keep writing |
| Journal Entry | Xoá bài | `.confirmationDialog` (destructive) → toast "Entry deleted · Undo" | |
| Journal Entry | Chạm vào từ có furigana | `ShoSheet` (small) | Nghĩa, âm đọc, nút nghe, "Add to review" |
| Notebook | Chạm từ | `ShoSheet` (medium) | Mini Word card + thứ tự nét |
| Word | "Add to notebook" | Toast success + icon bookmark nảy | |
| Writing | Nhấn giữ nút gợi ý / lần đầu vào | `ShoSheet` hoặc tooltip | Hướng dẫn Trace/Guided/Free (chỉ hiện 1 lần) |
| Toàn app | Lỗi mạng/dịch | Giữ `InlineError` + toast error khi lỗi ở hành động nền | |

### 4.2 Vào màn & tải lại (reload)
- **Vào màn lần đầu**: các khối nội dung fade + trượt lên 8 pt, **stagger** 0.05 s (Today: header → thẻ từ → thẻ câu → CTA). Chỉ chạy lần đầu mỗi phiên app, không chạy lại khi quay tab.
- **Lần tải đầu**: skeleton theo đúng bố cục (Today, Notebook list, Journal list, Word card). Dữ liệu về → cross-fade skeleton → nội dung (`standard`).
- **Pull-to-refresh** (Today, Notebook, Journal; sau này đồng bộ CloudKit): **đổi 2026-12-04 theo chủ dự án** — dùng indicator riêng `.shoRefreshable` thay `.refreshable` hệ thống: kéo xuống thì vòng ensō vẽ dần theo quãng kéo (ngưỡng 72 pt, rung nhẹ khi đủ), thả tay → nội dung dừng cách đỉnh 56 pt, `InkLoader` 28 pt quay tới khi xong (tối thiểu 0,6 s), rồi trượt về. Trên nền Ai (Today) vòng màu Mist.
- **Đổi tab**: giữ instant (chuẩn iOS), chỉ icon tab có `symbolEffect(.bounce)` khi chọn.
- **Push màn (Today → Word/Writing…)**: navigation hệ thống; thêm `navigationTransition(.zoom)` từ thẻ ở Today sang màn chi tiết (iOS 18+) → cảm giác "mở thẻ".
- **Lỗi → Thử lại**: nút thử lại chuyển sang loading tại chỗ, không nháy cả màn.
- **Số liệu** (streak, số thẻ đến hạn, thống kê): `contentTransition(.numericText())` khi đổi.

### 4.3 Khoảnh khắc "sống động" (điểm nhấn)
| Màn | Hiệu ứng | Ghi chú |
|---|---|---|
| **Today** | Mặt trời ở Brand Header "mọc" nhẹ (offset y + opacity) khi vào; streak đổi số bằng numericText; ô phiên đã xong được đóng dấu hanko nhỏ. | |
| **Word of the day** | Chữ lớn hiện bằng hiệu ứng mực loang (blur 8 → 0, scale 1.04 → 1). Nút loa: `symbolEffect(.variableColor)` khi đang đọc. Thứ tự nét: đã có, thêm nút replay. | |
| **Writing** | Nét đúng: mực "thấm" (độ dày nét tăng nhẹ rồi ổn định) + haptic success; sai: nét rung ngang 3 lần + chuyển xám rồi mờ đi + haptic warning; hoàn thành chữ: viền ô 田 sáng Kin chạy một vòng. | Thuộc Phase 2 khi có chấm nét thật — Phase 1 làm bằng mock |
| **Copy the phrase** | Mỗi ô 原稿用紙 viết xong: ô "khoá" lại với nét mực đậm lên; câu hoàn thành: dòng chữ dọc sáng dần từ trên xuống. | |
| **Review** | Thẻ lật 3D (`rotation3DEffect` trục Y, `standard`) thay fade; chọn rating: thẻ bay ra theo hướng (Again trái, Easy phải) và thẻ sau trượt lên; thanh tiến độ chạy. Hết thẻ: `CelebrationOverlay` nhỏ. | Reduce Motion → cross-fade |
| **Session complete** | Kịch bản ~1.2 s: (1) mặt trời Shu loang ra, (2) hanko 完 đóng xuống + haptic `.impact(.soft)`, (3) chữ fade lên, (4) StatCard đếm số từ 0 (stagger). Chạm để bỏ qua. | Điểm nhấn lớn nhất app |
| **Journal New → Entry** | `TranslatingView` (§3.1) → khi xong, câu tiếng Nhật hiện từng ký tự, furigana fade sau 0.2 s. | |
| **Journal Entry** | Chọn từ để ôn: chip đổi màu + dấu ✓ vẽ ra; "Add to review" → toast success. | |
| **Notebook** | Lọc/tìm: danh sách đổi bằng animation mặc định của `List` (thêm/bớt hàng). | |
| **Streak mốc (7/30/100 ngày)** | `CelebrationOverlay`: con dấu kỷ niệm + câu ことわざ. | Phase 2 khi có streak thật |

## 5. Kiến trúc & quy tắc
- Component + token ở `Core/DesignSystem`; ViewModel **chỉ** phát state (`isLoading`, `dialog: DialogItem?`, `toast`), không biết animation/haptic.
- `ToastItem` là struct thuần (kiểu, nội dung `LocalizedStringResource`, action Undo tuỳ chọn) đặt cạnh component. Xác nhận: ViewModel giữ `pendingConfirmation: Confirmation?` (enum: `.signOut`, `.leaveSession`, `.discardDraft`, `.deleteEntry`); View map sang `.alert` / `.confirmationDialog`.
- Mọi chuỗi vào `Localizable.xcstrings`.
- Test: ViewModel test luồng xác nhận (bấm Sign out → state chờ xác nhận → confirm → gọi repository). Snapshot/preview cho từng component trong `DesignSystemGallery`.
- Đo: không animation nào làm rơi khung hình ở ô viết (WritingPad ưu tiên vẽ nét, tắt hiệu ứng phụ khi đang kéo).

## 6. Chia đợt đề xuất
Chèn vào ROADMAP sau B8, trước B9 (B9 vẫn là hoàn thiện + PR):

- [x] **M0 · Spec HTML** (vẽ 2026-12-03, chờ duyệt) — `Motion.dc.html` (token, đường cong, haptic, Reduce Motion), `MotionOverlays.dc.html` (alert/confirmation/sheet/toast), `MotionLoading.dc.html` (InkLoader, skeleton, refresh, vào màn), `MotionMoments.dc.html` (Review, Session complete, Word, Translating) — có nút Replay, thêm vào `canvas.json`.
- [ ] **M1 · Motion foundation** — `Motion.swift` (token + helper Reduce Motion), `Haptics`, gom `Metrics.*Duration` cũ về token; Gallery có trang Motion.
- [ ] **M2 · Overlays** — alert/confirmationDialog hệ thống, `ShoSheet` style, `ShoToast` + `ToastCenter`, gắn: Sign out, thoát phiên, bỏ bản nháp, xoá entry (+ Undo), sheet chi tiết từ ở Notebook/Journal Entry, sheet cài đặt ở Me.
- [ ] **M3 · Loading & reload** — `InkLoader`, `ShoSkeleton`, skeleton cho Today/Notebook/Journal/Word, `.refreshable` Notebook/Journal, numericText cho số liệu, stagger vào màn, zoom transition Today → chi tiết.
- [ ] **M4a · Mực ô viết** — nét bút lông theo tốc độ, giữ bút thì mực loang, vuốt nhanh thả tay thì đuôi nhọn (`InkBrush`, `InkTrace` trong `Core/DesignSystem/Components/Writing`; đã bỏ `InkBleed` vì gây nhấp nháy). *(đã code 2026-12-04, chưa build/chưa duyệt)*
- [ ] **M4 · Khoảnh khắc** — Review lật/bay thẻ, Session complete kịch bản, Journal `TranslatingView`, Word mực loang, Phrase/Writing phản hồi (mock).
- Phase 2 (khi có data thật): Writing phản hồi nét theo chấm thật, Streak milestone, pull-to-refresh tuỳ biến khi có CloudKit sync.

Mỗi đợt theo quy trình chung: build sạch không warning → Simulator (thử cả Reduce Motion bật) → quay video/ảnh → duyệt.

## 7. Còn mở
- Vị trí đợt M0–M4 trong ROADMAP (đề xuất: sau B8, trước B9).
